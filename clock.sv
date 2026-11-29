`ifndef CLOCK_SV
`define CLOCK_SV

// 4.5 Mhz because 27 divides 4.5 exactly
// and 4.5 would be a speed that 8-bit computes in the 80s could handle.

module clock(
    input wire base_clk,  // 27Mhz input clock
    output wire clk_cpu,  // 4.5Mhz CPU output clock
    output wire clk_vdp,  // 4.5Mhz VDP output clock interleaved with CPU clock
    output wire clk_shared // 9Mhz shared clock for things used by both CPU and VDP
);

    parameter BASE_CLK_FREQ = 27_000_000;  // 27Mhz base clock frequency
    parameter CLK_TICKS = BASE_CLK_FREQ / 4_500_000;  // Number of base clock ticks per CPU clock cycle (6)
    parameter CLK_SHARED_TICKS = BASE_CLK_FREQ / 9_000_000;  // Number of base clock ticks per shared clock cycle (3)

    reg [2:0] counter = 0;  // 3-bit counter for clock division

    reg cpu = 0;    // start CPU low
    reg vdp = 1;    // start VDP high
    reg shared = 1; // start shared clock high
    
    always @(posedge base_clk) begin
        counter <= counter + 1;

        // 6 cycles for CPU and VDP clocks
        if(counter == CLK_TICKS - 1) begin
            counter <= 0;
            cpu <= ~cpu;
            vdp <= ~vdp;
        end

        // 3 cycles for shared clock, double the rate of CPU and VDP clocks
        // thus, the shared clock toggles on cpu and on vdp edges
        if(counter == CLK_SHARED_TICKS - 1 || counter == CLK_TICKS - 1) begin
            shared <= ~shared;
        end

    end

    assign clk_cpu = cpu;
    assign clk_vdp = vdp;
    assign clk_shared = shared;

endmodule

`endif