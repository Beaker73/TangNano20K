`default_nettype none

`include "ram.sv"

module ram_tb;

    reg [7:0] page;
    reg [12:0] addr;
    reg write_enable;
    reg [7:0] data_in;
    wire [7:0] data_out;
    reg clk = 0;
    always #1 clk = ~clk;

    ram dut (
        .clk(clk),
        .page(page),
        .addr(addr),
        .write_enable(write_enable),
        .data_in(data_in),
        .data_out(data_out)
    );


    integer errors  = 0;
    task store;
        input [7:0] p;
        input [12:0] a;
        input [7:0] d;
        begin
            page = p;
            addr = a;
            data_in = d;
            write_enable = 1;
            @(negedge clk);
            write_enable = 0;
        end
    endtask;

    task read;
        input [7:0] p;
        input [12:0] a;
        input [7:0] expected;
        begin
            page = p;
            addr = a;
            @(negedge clk);
            if( data_out !== expected ) begin
                errors = errors + 1;
                $display("Read error at page %0d addr %0d: expected %0h, got %0h", p, a, expected, data_out);
            end
        end
    endtask;

    initial begin

        $dumpfile("ram_tb.vcd");
        $dumpvars(0, ram_tb.clk, ram_tb.page, ram_tb.addr, ram_tb.write_enable, ram_tb.data_in, ram_tb.data_out);

        read(0, 0, 8'bx); // not written, should read as x

        store(0, 0, 8'hAA);
        read(0, 0, 8'hAA);

        // write block of 3 bytes
        store(1, 100, 8'b10101010);
        store(1, 101, 8'b10101010);
        store(1, 102, 8'b10101010);

        // now toggle the middle byte
        store(1, 101, 8'b01010101);
        
        // now only the middle should have changed
        read(1, 100, 8'b10101010);
        read(1, 101, 8'b01010101);
        read(1, 102, 8'b10101010);


        if(errors != 0) begin
            $display("Test failed with %0d errors", errors);
            $fatal;
        end else begin
            $display("Test passed");
           $finish;
        end
    end

endmodule; // ram_tb
