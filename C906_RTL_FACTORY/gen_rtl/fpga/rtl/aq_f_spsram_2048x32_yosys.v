/*
 * Explicit Yosys/Xilinx synthesis view for the C906 I-cache data SRAM.
 * Four byte-wide memories preserve the original byte-write interface and
 * provide a stable block-RAM inference shape.
 */
module aq_f_spsram_2048x32 (
  input  wire [10:0] A,
  input  wire        CEN,
  input  wire        CLK,
  input  wire [31:0] D,
  input  wire        GWEN,
  output wire [31:0] Q,
  input  wire [31:0] WEN
);

  localparam ADDR_WIDTH = 11;
  reg [ADDR_WIDTH-1:0] addr_holding;
  wire [ADDR_WIDTH-1:0] addr = CEN ? addr_holding : A;

  always @(posedge CLK) begin
    if (!CEN)
      addr_holding <= A;
  end

  genvar byte_idx;
  generate
    for (byte_idx = 0; byte_idx < 4; byte_idx = byte_idx + 1) begin : gen_byte_ram
      wire byte_we = !CEN && !GWEN && !WEN[byte_idx * 8 + 7];
      fpga_ram #(
        .DATAWIDTH(8),
        .ADDRWIDTH(ADDR_WIDTH)
      ) ram (
        .PortAClk(CLK),
        .PortAAddr(addr),
        .PortADataIn(D[byte_idx * 8 +: 8]),
        .PortAWriteEnable(byte_we),
        .PortADataOut(Q[byte_idx * 8 +: 8])
      );
    end
  endgenerate

endmodule
