// ============================================================================
// Module:      memory_management_unit
// Description: MMU — pass-through to block RAM. Address decoding layer
//              for future memory-mapped peripherals.
// Project:     MiniSRC Processor — ELEC 374
// ============================================================================

module memory_management_unit (
    input  wire        clk,
    input  wire        read_en,
    input  wire        write_en,
    input  wire [31:0] write_data,
    input  wire [31:0] addr,
    output wire [31:0] read_data
);

block_ram u_ram (
    .clk(clk), .read_en(read_en), .write_en(write_en),
    .write_data(write_data), .addr(addr), .read_data(read_data)
);

endmodule
