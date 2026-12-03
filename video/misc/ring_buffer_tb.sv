`default_nettype none

`include "ring_buffer.sv"

module ring_buffer_tb;

    // clock
    reg clk = 0;
    always #1 clk = ~clk;

    // testbench signals for the ring buffer
    reg reset = 1;
    reg write = 0;
    reg read = 0;
    reg [7:0] data_in;
    wire [7:0] data_out;
    wire full;
    wire empty;

integer errors = 0;

    task enqueue(input [7:0] data);
        begin
            @(posedge clk);
            write = 1;
            data_in = data;
            @(negedge clk);
            write = 0;
        end
    endtask

    task dequeue(output [7:0] data);
        begin
            @(posedge clk);
            read = 1;
            @(negedge clk);
            data = data_out;
            read = 0;
        end
    endtask

    task dequeue_check(input [7:0] expected);
        reg [7:0] data;
        begin
            dequeue(data);
            if (data !== expected) begin
                $display("Error: expected %h, got %h", expected, data);
                errors = errors + 1;
            end else begin
                $display("Success: expected %h, got %h", expected, data);
            end
        end
    endtask

    // instantiate the ring buffer
    ring_buffer #(
        .BITS(8),
        .ENTRIES(5) // not power of 2 to test wrap-around logic
    ) dut (
        .clk(clk),
        .rst(reset),
        .write(write),
        .read(read),
        .data_in(data_in),
        .data_out(data_out),
        .full(full),
        .empty(empty)
    );

    initial begin
        $dumpfile("ring_buffer_tb.vcd");
        $dumpvars(0, reset, clk, read, write, data_in, data_out, full, empty, dut.wr_ptr, dut.rd_ptr, dut.count);
        
        reset = 1;
        #4;
        @(posedge clk);
        reset = 0;

        // enqueue some data
        enqueue(8'h11);
        enqueue(8'haa);
        enqueue(8'hbb);
        enqueue(8'hcc);
        if(full !== 0) begin
            $display("Error: buffer should not be full yet");
            errors = errors + 1;
        end
        enqueue(8'hdd);
        if(full !== 1) begin
            $display("Error: buffer should be full");
            errors = errors + 1;
        end

        // dequeue and check data
        dequeue_check(8'h11);
        dequeue_check(8'haa);
        dequeue_check(8'hbb);
        dequeue_check(8'hcc);
        if(empty !== 0) begin
            $display("Error: buffer should not be empty yet");
            errors = errors + 1;
        end
        dequeue_check(8'hdd);
        if(empty !== 1) begin
            $display("Error: buffer should be empty");
            errors = errors + 1;
        end
        dequeue_check(8'h00);

        if (errors != 0) begin
            $display("Test failed with %0d errors", errors);
        end else begin
            $display("Test passed");
        end

        $finish;
    end

endmodule