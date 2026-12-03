`default_nettype none

`ifndef CLOCK_SV
`define CLOCK_SV

`include "clock_pll.sv"

// 5.3 Mhz because 21.2 divided by 4 is 5.3
// and 5.3 would be a speed that 8-bit computers in the 80s could handle.

module clock(
    
    input  wire clk_core,       //  27.0 Mhz input clock
    input  wire ext_reset,      //  external reset signal

    output wire clk_pixel,      //  21.2 Mhz pixel clock
    output wire clk_pixelData,  // 106.0 Mhz pixel data clock (5 x Pixel for HDMI bit output)
    output wire cs_cpu,         //   5.3 Mhz CPU clock (as chip select, inverted VDP cs)
    output wire cs_vdp,         //   5.3 Mhz VDP clock (as chip select)
    output wire cs_aud,         //   5.3 Mhz Audio clock (as chip select)
    output wire cs_blt,         //   5.3 Mhz Blitter clock (as chip select)
    
    output wire reset           // reset signal derived from PLL lock and external reset

);

    parameter BASE_CLK_FREQ = 27_000_000;  // 27Mhz base clock frequency

    // use PLL to generate the HDMI pixel clock for 640x480 resolution
    wire locked;
    pll pixelClocks (
        .clk       (clk_core),
        .pixel_clk (clk_pixel),
        .fast_clk  (clk_pixelData),
        .locked    (locked)
    );

    // reset when either external reset, or when PLL is not locked yet.
    assign reset = ext_reset | ~locked;

    // now we derive a vdp and cpu clock
    // they will be 1/4th of the pixel clock frequency
    // but they will interleave. So when one is high, the other is low.

    reg [1:0] ticks = 0;
    
    reg cs_vdp_reg;
    reg cs_cpu_reg;
    reg cs_aud_reg;
    reg cs_blt_reg;

    always @(posedge clk_pixel) begin

        // tick the counter every pixel pos clock edge
        ticks <= ticks + 1; // auto wrap every 4 ticks

        // generate chip select pulses for CPU and VDP based on tick count
        cs_cpu_reg <= (ticks == 0);
        cs_aud_reg <= (ticks == 1);
        cs_vdp_reg <= (ticks == 2);
        cs_blt_reg <= (ticks == 3);
    end;

    assign cs_vdp = cs_vdp_reg;
    assign cs_cpu = cs_cpu_reg;
    assign cs_aud = cs_aud_reg;
    assign cs_blt = cs_blt_reg;

endmodule

`endif