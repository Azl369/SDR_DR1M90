module cdc_pulse_toggle #(
    parameter integer DEST_SYNC_FF = 2  // 建议 2~3
)(
    input  wire src_clk,
    input  wire src_rst,     // 高有效复位
    input  wire src_pulse,   // 源域 1-cycle 脉冲（或至少是“事件脉冲”）

    input  wire dest_clk,
    input  wire dest_rst,    // 高有效复位
    output wire dest_pulse   // 目标域 1-cycle 脉冲
);

    // 1) 源域：事件翻转寄存器
    reg src_toggle;
    always @(posedge src_clk) begin
        if (src_rst)
            src_toggle <= 1'b0;
        else if (src_pulse)
            src_toggle <= ~src_toggle;
    end

    // 2) 目标域：多级同步
    reg [DEST_SYNC_FF-1:0] sync_ff;
    integer i;
    always @(posedge dest_clk) begin
        if (dest_rst) begin
            sync_ff <= {DEST_SYNC_FF{1'b0}};
        end else begin
            sync_ff[0] <= src_toggle;
            for (i = 1; i < DEST_SYNC_FF; i = i + 1)
                sync_ff[i] <= sync_ff[i-1];
        end
    end

    // 3) 目标域：检测翻转 => 生成 1-cycle 脉冲
    reg last;
    always @(posedge dest_clk) begin
        if (dest_rst)
            last <= 1'b0;
        else
            last <= sync_ff[DEST_SYNC_FF-1];
    end

    assign dest_pulse = sync_ff[DEST_SYNC_FF-1] ^ last;

endmodule
