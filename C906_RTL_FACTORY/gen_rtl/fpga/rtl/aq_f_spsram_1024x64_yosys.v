/*
 * Yosys/Xilinx synthesis view for the C906 D-cache data SRAM.
 *
 * The original FPGA model builds the 64-bit word from 64 independent
 * one-bit memories.  Yosys consequently maps the cache to distributed
 * RAM256X1S cells.  C906 drives WEN in byte-replicated groups, so eight
 * byte-wide memories preserve the write semantics and infer block RAM.
 */
module aq_f_spsram_1024x64 #(
  parameter ADDR_WIDTH = 10,
  parameter DATA_WIDTH = 64,
  parameter WRAP_SIZE  = 8
) (
  input  wire [ADDR_WIDTH-1:0] A,
  input  wire                  CEN,
  input  wire                  CLK,
  input  wire [DATA_WIDTH-1:0] D,
  input  wire                  GWEN,
  output wire [DATA_WIDTH-1:0] Q,
  input  wire [DATA_WIDTH-1:0] WEN
);

  reg [ADDR_WIDTH-1:0] addr_holding;
  wire [ADDR_WIDTH-1:0] addr = CEN ? addr_holding : A;

  always @(posedge CLK) begin
    if (!CEN)
      addr_holding <= A;
  end

  genvar byte_idx;
  generate
    for (byte_idx = 0; byte_idx < DATA_WIDTH / 8; byte_idx = byte_idx + 1) begin : gen_byte_ram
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
