// ============================================================================
// Module:      block_ram
// Description: 1024-word x 32-bit synchronous block RAM. Initialized from
//              program.hex at synthesis/simulation time. Word-addressed.
// Project:     MiniSRC Processor — ELEC 374
// ============================================================================

module block_ram (
    input  wire        clk,
    input  wire        read_en,
    input  wire        write_en,
    input  wire [31:0] write_data,
    input  wire [31:0] addr,
    output reg  [31:0] read_data
);

reg [31:0] mem [0:1023];
wire [29:0] word_addr;
assign word_addr = addr[31:2];

always @(posedge clk) begin
    if (write_en)
        mem[word_addr] <= write_data;
    read_data <= mem[word_addr];
end

initial $readmemh("program.hex", mem);

endmodule
