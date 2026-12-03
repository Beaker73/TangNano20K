`default_nettype none

`include "vdp.sv"

module vdp_tb;

    reg clk = 0;
    always #1 clk = ~clk;
    reg cs_vdp = 0;
    always #4 cs_vdp = ~cs_vdp;

    vdp dut(
        .clk(clk),
        .cs_vdp(cs_vdp)
    );

    initial begin
        $dumpfile("vdp_tb.vcd");
        $dumpvars(0, clk, cs_vdp);


        #100 $finish;
    end

endmodule;