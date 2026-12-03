`default_nettype none

`ifndef RAM_SV
`define RAM_SV

module ram(
    input clk,          // 21.2 Mhz (pixel) clock
    input [7:0] page,   // upto 256 pages
    input [12:0] addr,  // 8k pages
    input write_enable,
    input [7:0] data_in,
    output reg [7:0] data_out
);

    parameter P = 256; // number of pages we have in the system

    reg [7:0] memory [0:P-1][0:8191]; // P pages of 8k each

    always @(posedge clk) begin
        if( write_enable )
            memory[page][addr] <= data_in;  
        data_out <= memory[page][addr];
    end

endmodule // ram

`endif /* RAM_SV */