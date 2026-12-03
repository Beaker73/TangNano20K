`default_nettype none

`ifndef RING_BUFFER_SV
`define RING_BUFFER_SV

module ring_buffer #(
    parameter BITS = 8,
    parameter ENTRIES = 320
)(
    input wire clk,
    input wire rst,
    input wire write,
    input wire read,
    input wire [BITS-1:0] data_in,
    output reg [BITS-1:0] data_out,
    output full,
    output empty
);

    // internal pointers
    reg [$clog2(ENTRIES)-1:0] wr_ptr = 0;
    reg [$clog2(ENTRIES)-1:0] rd_ptr = 0;
    reg [$clog2(ENTRIES):0] count;

    // internal memory
    reg [BITS-1:0] mem[0:ENTRIES-1];

    always @(posedge clk) begin
        if (rst) begin
            // reset, clear the pointers and status flags
            wr_ptr <= 0;
            rd_ptr <= 0;
            count <= 0;
        end else begin
            if (write && !full) begin
                mem[wr_ptr] <= data_in;   // write data to memory
                
                // cannot trust auto wrap-arround, since we could have ENTRIES not being a power of 2
                if(wr_ptr + 1 == ENTRIES)
                    wr_ptr <= 0;
                else
                    wr_ptr <= wr_ptr + 1;     // increment write pointer

                count <= count + 1;
            end
            if(read) begin
                if (!empty) begin
                    data_out <= mem[rd_ptr];   // read data from memory

                    // cannot trust auto wrap-arround, since we could have ENTRIES not being a power of 2
                    if(rd_ptr + 1 == ENTRIES)
                        rd_ptr <= 0;
                    else
                        rd_ptr <= rd_ptr + 1;

                    count <= count - 1;
                end
                else
                    data_out <= 0;
            end
        end
    end

    assign full = (count == ENTRIES);
    assign empty = (count == 0);

endmodule

`endif  // RING_BUFFER_SV