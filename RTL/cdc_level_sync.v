module cdc_level_sync #(
    parameter integer DEST_SYNC_FF = 4,
    parameter integer SRC_INPUT_REG = 1
)(
    input  wire src_clk,
    input  wire src_rst,   // 高有效（可选，不用也行）
    input  wire src_in,

    input  wire dest_clk,
    input  wire dest_rst,  // 高有效（可选，不用也行）
    output wire dest_out
);

    // 可选：源域先打一拍（对应 SRC_INPUT_REG=1）
    reg src_in_r;
    always @(posedge src_clk) begin
        if (src_rst) src_in_r <= 1'b0;
        else         src_in_r <= src_in;
    end
    wire src_sig = (SRC_INPUT_REG) ? src_in_r : src_in;

    // 目标域多级同步（对应 DEST_SYNC_FF）
    reg [DEST_SYNC_FF-1:0] sync_ff;
    integer i;
    always @(posedge dest_clk) begin
        if (dest_rst) begin
            sync_ff <= {DEST_SYNC_FF{1'b0}};
        end else begin
            sync_ff[0] <= src_sig;
            for (i=1; i<DEST_SYNC_FF; i=i+1)
                sync_ff[i] <= sync_ff[i-1];
        end
    end

    assign dest_out = sync_ff[DEST_SYNC_FF-1];
endmodule
