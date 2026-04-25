module LVDS_RX_Capture #(
    parameter integer DATA_W = 12,
    parameter integer ADDR_W = 12,
    // PACK_MODE=5: AD9361 LVDS mode9 frame decode and 64-bit IQ pack.
    // Other modes keep legacy direct packing.
    parameter integer PACK_MODE = 2
)(
    input                   I_sys_clk,
    input                   I_sys_rst_n,
    input                   I_cap_rst_n_cfg,
    input                   I_cap_en_cfg,
    input                   I_cap_clr_cfg,
    input      [ADDR_W-1:0] I_rd_addr_cfg,
    output reg [31:0]       O_cap_status,
    output reg [31:0]       O_cap_data,

    input                   I_data_clk,
    input                   I_frame,
    input                   I_swap_port_sel,
    input      [DATA_W-1:0] I_data
);
    localparam integer DEPTH32 = (1 << ADDR_W);
    localparam integer DEPTH64 = (1 << (ADDR_W - 1));

    reg [63:0] mem64 [0:DEPTH64-1];

    wire [DATA_W-1:0] iddr_q0_w;
    wire [DATA_W-1:0] iddr_q1_w;
    wire frame_q0_w;
    wire frame_q1_w;
    wire [DATA_W-1:0] cap_data_w;

    reg [11:0] i_s12_r;
    reg [11:0] q_s12_r;
    reg [3:0]  frame_hist_r;
    reg        frame_lock_r;
    reg [31:0] sample32_hold_r;
    reg        sample32_hold_v_r;

`ifdef ANLOGIC_DR1
    genvar gi;
    generate
        for (gi = 0; gi < DATA_W; gi = gi + 1) begin : G_IDDR
            DR1_LOGIC_IDDR #(
                .ASYNCRST("DISABLE"),
                .PIPEMODE("PIPED")
            ) U_DR1_LOGIC_IDDR (
                .q0 (iddr_q0_w[gi]),
                .q1 (iddr_q1_w[gi]),
                .clk(I_data_clk),
                .d  (I_data[gi]),
                .rst(1'b0)
            );
        end
    endgenerate

    DR1_LOGIC_IDDR #(
        .ASYNCRST("DISABLE"),
        .PIPEMODE("PIPED")
    ) U_DR1_LOGIC_IDDR_FRAME (
        .q0 (frame_q0_w),
        .q1 (frame_q1_w),
        .clk(I_data_clk),
        .d  (I_frame),
        .rst(1'b0)
    );
`else
    // Generic fallback for simulation/non-ANLOGIC targets.
    reg [DATA_W-1:0] iddr_q0_r;
    reg [DATA_W-1:0] iddr_q1_r;
    assign iddr_q0_w = iddr_q0_r;
    assign iddr_q1_w = iddr_q1_r;
    always @(posedge I_data_clk) begin
        iddr_q0_r <= I_data;
    end
    always @(negedge I_data_clk) begin
        iddr_q1_r <= I_data;
    end

    reg frame_q0_r;
    reg frame_q1_r;
    assign frame_q0_w = frame_q0_r;
    assign frame_q1_w = frame_q1_r;
    always @(posedge I_data_clk) begin
        frame_q0_r <= I_frame;
    end
    always @(negedge I_data_clk) begin
        frame_q1_r <= I_frame;
    end
`endif

    assign cap_data_w = (PACK_MODE == 5) ? {{(DATA_W-12){1'b0}}, 12'h0} :
                        (PACK_MODE == 0) ? {{(DATA_W-12){1'b0}}, iddr_q0_w} :
                        (PACK_MODE == 1) ? {{(DATA_W-12){1'b0}}, iddr_q1_w} :
                        (PACK_MODE == 3) ? {{(DATA_W-12){1'b0}}, iddr_q0_w[5:0],  iddr_q1_w[5:0]} :
                        (PACK_MODE == 4) ? {{(DATA_W-24){1'b0}}, iddr_q1_w[11:0], iddr_q0_w[11:0]} :
                                           {{(DATA_W-12){1'b0}}, iddr_q0_w[11:6], iddr_q1_w[11:6]};

    reg clr_tog_sys;
    always @(posedge I_sys_clk or negedge I_sys_rst_n) begin
        if (!I_sys_rst_n) begin
            clr_tog_sys <= 1'b0;
        end else if (I_cap_clr_cfg) begin
            clr_tog_sys <= ~clr_tog_sys;
        end
    end

    reg [1:0] cap_rst_sync;
    reg [1:0] cap_en_sync;
    reg [2:0] clr_tog_sync;
    always @(posedge I_data_clk) begin
        cap_rst_sync <= {cap_rst_sync[0], I_cap_rst_n_cfg};
        cap_en_sync  <= {cap_en_sync[0],  I_cap_en_cfg};
        clr_tog_sync <= {clr_tog_sync[1:0], clr_tog_sys};
    end

    wire cap_rst_n_w  = cap_rst_sync[1];
    wire cap_en_w     = cap_en_sync[1];
    wire clr_pulse_w  = clr_tog_sync[2] ^ clr_tog_sync[1];

    reg [ADDR_W:0] wr_ptr32_bin;
    reg            cap_done_w;
    reg            cap_ovf_w;

    wire [5:0] data_p_w = I_swap_port_sel ? iddr_q0_w[5:0]  : iddr_q0_w[11:6];
    wire [5:0] data_n_w = I_swap_port_sel ? iddr_q1_w[5:0]  : iddr_q1_w[11:6];
    wire       frame_is_ch0_w = (frame_hist_r == 4'b0011);
    wire       frame_is_ch1_w = (frame_hist_r == 4'b1100);
    wire       frame_valid_w  = frame_is_ch0_w | frame_is_ch1_w;
    wire       frame_start_w  = frame_is_ch1_w;
    wire       sample_valid_w = frame_lock_r ? frame_valid_w : frame_start_w;

    wire [15:0] i16_w = {4'b0001, i_s12_r};
    wire [15:0] q16_w = {frame_is_ch1_w ? 4'h2 : 4'h0, q_s12_r};
    wire [31:0] sample32_w = {q16_w, i16_w};

    wire fifo_full_w = (wr_ptr32_bin >= DEPTH32);

    always @(posedge I_data_clk) begin
        if (!cap_rst_n_w) begin
            i_s12_r       <= 12'd0;
            q_s12_r       <= 12'd0;
            frame_hist_r  <= 4'd0;
            frame_lock_r  <= 1'b0;
        end else if (clr_pulse_w || !cap_en_w) begin
            i_s12_r       <= 12'd0;
            q_s12_r       <= 12'd0;
            frame_hist_r  <= 4'd0;
            frame_lock_r  <= 1'b0;
        end else begin
            i_s12_r      <= {i_s12_r[5:0], data_p_w};
            q_s12_r      <= {q_s12_r[5:0], data_n_w};
            frame_hist_r <= {frame_hist_r[1:0], frame_q0_w, frame_q1_w};
            if (!frame_lock_r && frame_start_w) begin
                frame_lock_r <= 1'b1;
            end
        end
    end

    always @(posedge I_data_clk) begin
        if (!cap_rst_n_w) begin
            wr_ptr32_bin      <= {(ADDR_W+1){1'b0}};
            sample32_hold_r   <= 32'd0;
            sample32_hold_v_r <= 1'b0;
            cap_done_w <= 1'b0;
            cap_ovf_w  <= 1'b0;
        end else if (clr_pulse_w) begin
            wr_ptr32_bin      <= {(ADDR_W+1){1'b0}};
            sample32_hold_r   <= 32'd0;
            sample32_hold_v_r <= 1'b0;
            cap_done_w <= 1'b0;
            cap_ovf_w  <= 1'b0;
        end else if (cap_en_w) begin
            if (PACK_MODE == 5) begin
                if (sample_valid_w) begin
                    if (!sample32_hold_v_r) begin
                        sample32_hold_r   <= sample32_w;
                        sample32_hold_v_r <= 1'b1;
                    end else begin
                        if (wr_ptr32_bin <= (DEPTH32 - 2)) begin
                            mem64[wr_ptr32_bin[ADDR_W:1]] <= {sample32_w, sample32_hold_r};
                            wr_ptr32_bin <= wr_ptr32_bin + 2'b10;
                            sample32_hold_v_r <= 1'b0;
                            if (wr_ptr32_bin == (DEPTH32 - 2)) begin
                                cap_done_w <= 1'b1;
                            end
                        end else begin
                            cap_done_w <= 1'b1;
                            cap_ovf_w  <= 1'b1;
                        end
                    end
                end
            end else begin
                if (!fifo_full_w) begin
                    mem64[wr_ptr32_bin[ADDR_W:1]] <= {32'd0, cap_data_w};
                    wr_ptr32_bin <= wr_ptr32_bin + 1'b1;
                    if (wr_ptr32_bin == (DEPTH32 - 1)) begin
                        cap_done_w <= 1'b1;
                    end
                end else begin
                    cap_done_w <= 1'b1;
                    cap_ovf_w  <= 1'b1;
                end
            end
        end
    end

    wire [ADDR_W:0] wr_ptr_gray_w = wr_ptr32_bin ^ (wr_ptr32_bin >> 1);
    reg  [ADDR_W:0] wr_ptr_gray_s1;
    reg  [ADDR_W:0] wr_ptr_gray_s2;
    reg             done_s1, done_s2;
    reg             ovf_s1, ovf_s2;
    reg             frame_lock_s1, frame_lock_s2;
    reg  [3:0]      frame_hist_s1, frame_hist_s2;

    always @(posedge I_sys_clk or negedge I_sys_rst_n) begin
        if (!I_sys_rst_n) begin
            wr_ptr_gray_s1 <= {(ADDR_W+1){1'b0}};
            wr_ptr_gray_s2 <= {(ADDR_W+1){1'b0}};
            done_s1 <= 1'b0;
            done_s2 <= 1'b0;
            ovf_s1  <= 1'b0;
            ovf_s2  <= 1'b0;
            frame_lock_s1 <= 1'b0;
            frame_lock_s2 <= 1'b0;
            frame_hist_s1 <= 4'd0;
            frame_hist_s2 <= 4'd0;
        end else begin
            wr_ptr_gray_s1 <= wr_ptr_gray_w;
            wr_ptr_gray_s2 <= wr_ptr_gray_s1;
            done_s1 <= cap_done_w;
            done_s2 <= done_s1;
            ovf_s1  <= cap_ovf_w;
            ovf_s2  <= ovf_s1;
            frame_lock_s1 <= frame_lock_r;
            frame_lock_s2 <= frame_lock_s1;
            frame_hist_s1 <= frame_hist_r;
            frame_hist_s2 <= frame_hist_s1;
        end
    end

    function [ADDR_W:0] f_gray2bin;
        input [ADDR_W:0] g;
        integer i;
        begin
            f_gray2bin[ADDR_W] = g[ADDR_W];
            for (i = ADDR_W-1; i >= 0; i = i - 1) begin
                f_gray2bin[i] = f_gray2bin[i+1] ^ g[i];
            end
        end
    endfunction

    wire [ADDR_W:0] wr_ptr_bin_sys = f_gray2bin(wr_ptr_gray_s2);

    wire [ADDR_W-2:0] rd_word_idx_w = I_rd_addr_cfg[ADDR_W-1:1];
    wire              rd_hi_w       = I_rd_addr_cfg[0];

    always @(posedge I_sys_clk) begin
        O_cap_data <= rd_hi_w ? mem64[rd_word_idx_w][63:32] : mem64[rd_word_idx_w][31:0];
    end

    always @(posedge I_sys_clk or negedge I_sys_rst_n) begin
        if (!I_sys_rst_n) begin
            O_cap_status <= 32'h0;
        end else begin
            O_cap_status[0]      <= done_s2;
            O_cap_status[1]      <= ovf_s2;
            O_cap_status[2]      <= I_cap_en_cfg;
            O_cap_status[3]      <= I_cap_rst_n_cfg;
            O_cap_status[8]      <= frame_lock_s2;
            O_cap_status[12:9]   <= frame_hist_s2;
            O_cap_status[15:4]   <= wr_ptr_bin_sys[ADDR_W-1:0];
            O_cap_status[31:16]  <= DEPTH32[15:0];
        end
    end
endmodule
