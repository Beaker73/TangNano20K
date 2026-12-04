`default_nettype none

`include "../hdmi/raster.sv"
`include "lowres_raster.sv"

module lowres_raster_tb;

    reg clk = 0;
    always #1 clk = ~clk;
    
    reg [1:0] cs_cnt = 0;
    always @(posedge clk) cs_cnt <= cs_cnt + 1;
    wire cs_vdp;
    assign cs_vdp = cs_cnt === 3;

    reg [9:0] x;
    reg [9:0] y;
    reg hsync;
    reg vsync;
    reg visible;

    wire [8:0] low_x;
    wire [8:0] low_y;
    wire visible_low;

    wire [9:0] x_delayed;
    wire [9:0] y_delayed;
    wire visible_delayed;
    wire hsync_delayed;
    wire vsync_delayed;

    lowres_raster dut(
        .clk(clk),
        .cs_vdp(cs_vdp),
        
        .x(x),
        .y(y),
        .visible(visible),
        .hsync(hsync),
        .vsync(vsync),

        .low_x(low_x),
        .low_y(low_y),
        .visible_low(visible_low),

        .x_delayed(x_delayed),
        .y_delayed(y_delayed),
        .visible_delayed(visible_delayed),
        .hsync_delayed(hsync_delayed),
        .vsync_delayed(vsync_delayed)
    );

    integer errors = 0;
    task check(input [9:0] hx, input [9:0] hy, input hvis, input [8:0] lx, input [8:0] ly, input lvis);
        
        begin
            #6;
            x = hx;
            y = hy;
            visible = hvis;
            #2;
            if (low_x !== lx || low_y !== ly || visible_low !== lvis) begin
                $display("Expectation failed at time %t: hx=%d hy=%d hvis=%d lx=[exp: %d, act: %d] ly=[exp: %d, act: %d] lvis=[exp: %d, act:%d]", $time, hx, hy, hvis, lx, low_x, ly, low_y,lvis, visible_low);
                errors = errors + 1;
            end
        end

    endtask

    initial begin
        $dumpfile("lowres_raster_tb.vcd");
        $dumpvars(0, clk, cs_vdp, x, y, visible, low_x, low_y, visible_low, dut);

        check(0, 0, 1, 0, 0, 1);
        check(4, 0, 1, 1, 0, 1);
        check(799, 0, 0, 199, 0, 1);
        check(799, 1, 0, 399, 0, 0);
        check(0, 480, 0, 0, 240, 0);

        if (errors != 0) begin
            $display("Test failed with %d errors", errors);
            $fatal;
        end else begin
            $display("Test passed");
        end

        $finish;
    end

endmodule