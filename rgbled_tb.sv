`include "rgbled.sv"

module rgbled_tb;

    reg clk;
    reg rst;
    reg [23:0] rgb;
    reg cs;
    wire WS2812;

    rgbled dut (
        .clk(clk),
        .rst(rst),
        .rgb(rgb),
        .cs(cs),
        .WS2812(WS2812)
    );

    initial begin
        clk = 0;
        forever #1 clk = ~clk; // 1 time unit clock period
    end

    initial begin

        $dumpfile("rgbled_tb.vcd");
        $dumpvars(0, rgbled_tb.clk, rgbled_tb.rgb, rgbled_tb.cs, rgbled_tb.WS2812, dut.state, dut.counter, dut.data, dut.bits_left);

        cs = 0;
        rgb = 24'haaaaaa; // Red color
        #10;
        cs = 1;
        #10;
        cs = 0;

        #(34 * 24 * 2); // Wait for the duration of the RGB data transmission
        #100; // Small delay before finishing the simulation
        $finish; // End the simulation after the wait
    end

endmodule; // rgbled_tb