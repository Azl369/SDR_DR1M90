`timescale 1ns/1ps

// Lightweight simulation model for DR1_SOFT_FIFO50.
module DR1_SOFT_FIFO50
(
  input   [49:0] di,
  input          clkr,
  input          rrst,
  input          re,
  input          clkw,
  input          wrst,
  input          we,
  output reg [49:0] dout,
  output         empty_flag,
  output         aempty,
  output         full_flag,
  output         afull,
  output reg     valid,
  output reg     overflow,
  output reg     underflow,
  output reg     wr_success,
  output [7:0]   rdusedw,
  output [7:0]   wrusedw,
  output         wr_rst_done,
  output         rd_rst_done
);
  localparam DEPTH = 256;
  reg [49:0] mem [0:DEPTH-1];
  reg [7:0] wr_ptr;
  reg [7:0] rd_ptr;
  reg [8:0] count;

  assign empty_flag = (count == 0);
  assign full_flag  = (count == DEPTH);
  assign aempty     = (count <= 2);
  assign afull      = (count >= DEPTH-3);
  assign rdusedw    = count[7:0];
  assign wrusedw    = count[7:0];
  assign wr_rst_done = ~(wrst | rrst);
  assign rd_rst_done = ~(wrst | rrst);

  always @(posedge clkw or posedge wrst or posedge rrst) begin
    if (wrst || rrst) begin
      wr_ptr <= 0;
      count <= 0;
      wr_success <= 1'b0;
      overflow <= 1'b0;
    end else begin
      wr_success <= 1'b0;
      overflow <= 1'b0;
      if (we) begin
        if (!full_flag) begin
          mem[wr_ptr] <= di;
          wr_ptr <= wr_ptr + 1'b1;
          count <= count + 1'b1;
          wr_success <= 1'b1;
        end else begin
          overflow <= 1'b1;
        end
      end
    end
  end

  always @(posedge clkr or posedge rrst or posedge wrst) begin
    if (rrst || wrst) begin
      rd_ptr <= 0;
      dout <= 50'd0;
      valid <= 1'b0;
      underflow <= 1'b0;
    end else begin
      valid <= 1'b0;
      underflow <= 1'b0;
      if (re) begin
        if (!empty_flag) begin
          dout <= mem[rd_ptr];
          rd_ptr <= rd_ptr + 1'b1;
          count <= count - 1'b1;
          valid <= 1'b1;
        end else begin
          underflow <= 1'b1;
        end
      end
    end
  end
endmodule
