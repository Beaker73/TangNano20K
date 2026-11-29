`include "clock.sv"

module clock_tb;

    reg base_clk;
    wire clk_cpu;
    wire clk_vdp;
    wire clk_shared;

    clock dut (
        .base_clk(base_clk),
        .clk_cpu(clk_cpu),
        .clk_vdp(clk_vdp),
        .clk_shared(clk_shared)
    );

    // base clock 10ns per toggle
    initial begin
        base_clk = 0;
        forever #10 base_clk = ~base_clk;
    end

    // every 6 base clock ticks the vpd and cpu clock should switch places
    // check for 100 cycles
    initial begin:loop

        integer i;

        $dumpfile("clock_tb.vcd");
        $dumpvars(0, clock_tb.base_clk, clock_tb.clk_shared, clock_tb.clk_cpu, clock_tb.clk_vdp);

        for (i = 0; i < 100; i = i + 1) begin
            $display("Cycle %0d: base_clk=%0b, clk_cpu=%0b, clk_vdp=%0b", i, base_clk, clk_cpu, clk_vdp);
            if (clk_cpu === clk_vdp) begin
                $display("Error at time %t, cycle %0d: cpu and vdp should never match", $time, i);
                $fatal;
            end
            if(clk_cpu !== i[0]) begin
                $display("Error at time %t, cycle %0d: cpu clock does not match expected value (expected %0b, got %0b)", $time, i, i[0], clk_cpu);
                $fatal;
            end

            if(clk_shared !== 1) begin
                $display("Error at time %t, cycle %0d: shared clock does not match expected value (expected %0b, got %0b)", $time, i, 1, clk_shared);
                $fatal;
            end
            #(3 * 20);  // wait for 3 base clock ticks

            if(clk_shared !== 0) begin
                $display("Error at time %t, cycle %0d: shared clock should have toggled after 3 base clock ticks", $time, i);
                $fatal;
            end
            #(3 * 20);  // wait for 3 base clock ticks
        end
        $finish;

    end

endmodule;