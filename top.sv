`default_nettype none

`include "rgbled.sv"
`include "clock.sv"
`include "ram.sv"
`include "video/hdmi/screen.sv"
`include "video/vdp/vdp.sv"

module top(
    input wire btn1,                    // button 1 - used as external reset signal
    input wire btn2,
    input wire clk,                     // input base 27 MHz clock

    // LEDS
    output wire [5:0] leds,
    output wire ws2812,

    // HDMI
    output wire       tmds_clk_p,
    output wire       tmds_clk_n,
    output wire [2:0] tmds_data_p,
    output wire [2:0] tmds_data_n
);


    wire reset;
    wire clk_pixel;
    wire clk_pixelData;
    wire cs_vdp;
    wire cs_cpu;
    wire cs_aud;
    wire cs_blt;

    // clock signals used by the system
    clock clock_inst(
        // in
        .clk_core(clk),                  // input base 27 MHz clock
        .ext_reset(btn1),                // we will use button 1 as the external reset signal
        // outputs
        .clk_pixel(clk_pixel),           //  21.2 Mhz pixel clock
        .clk_pixelData(clk_pixelData),   // 106.0 Mhz pixel data clock (5 x Pixel for HDMI bit output)
        .cs_vdp(cs_vdp),                 //   5.3 Mhz VDP clock
        .cs_cpu(cs_cpu),                 //   5.3 Mhz CPU clock (inverted VDP clock)
        .cs_aud(cs_aud),                 //   5.3 Mhz Audio clock (as chip select)
        .cs_blt(cs_blt),                 //   5.3 Mhz Blitter clock (as chip select)
        .reset(reset)                    // reset signal derived from PLL lock and external reset
    );

    wire[7:0] ram_write;
    wire [7:0] ram_page;
    wire [12:0] ram_addr;
    wire [7:0] ram_data_in;
    wire [7:0] ram_data_out;
    ram ram(
        .clk(clk),
        .page(ram_page),
        .addr(ram_addr),
        .write_enable(ram_write),
        .data_in(ram_data_in),
        .data_out(ram_data_out)
    );


    // button2 will toggle scanlines so we can actually see the effect
    reg btn2_prev;
    reg scanlines = 0;
    always @(posedge clk) begin
        btn2_prev <= btn2;

        if(reset)
            scanlines <= 0;
        else if (btn2 && !btn2_prev)
            scanlines <= ~scanlines;
    end

    wire vdp_ram_read;
    wire vdp_ram_write;
    wire [7:0] vdp_ram_page;
    wire [12:0] vdp_ram_addr;
    wire [7:0] vdp_ram_data_in;
    wire [7:0] vdp_ram_data_out;

    // raster signals for HDMI output
    wire [9:0] x;
    wire [9:0] y;
    wire [23:0] rgb;
    wire hsync;
    wire vsync;
    wire visible;

    vdp vdp(
        .clk(clk_pixel),
        .cs_vdp(cs_vdp),

        .scanlines(scanlines),

        // ram bus
        .ram_read(vdp_ram_read),
        .ram_write(vdp_ram_write),
        .ram_page(vdp_ram_page),
        .ram_addr(vdp_ram_addr),
        .ram_data_in(vdp_ram_data_in),
        .ram_data_out(vdp_ram_data_out),

        // raster
        .x(x),
        .y(y),
        .rgb(rgb),
        .hsync(hsync),
        .vsync(vsync),
        .visible(visible)
    );

    // for now VDP is the only one, so directly pass
    assign ram_write = vdp_ram_write;
    assign ram_page = vdp_ram_page;
    assign ram_addr = vdp_ram_addr;
    assign ram_data_in = vdp_ram_data_in;
    assign vdp_ram_data_out = ram_data_out;


    rgbled state_led(
        .clk(clk),
        .rgb(reset ? 24'h442200 : 24'h004400),
        .WS2812(ws2812)
    );


    screen screen(
        .clk_pixel(clk_pixel),
        .clk_pixelData(clk_pixelData),
        .reset(reset),

        .x(x),
        .y(y),
        .hsync(hsync),
        .vsync(vsync),
        .visible(visible),
        .rgb(rgb),

        .tmds_clk_p(tmds_clk_p),
        .tmds_clk_n(tmds_clk_n),
        .tmds_d_p(tmds_data_p),
        .tmds_d_n(tmds_data_n)
    );

endmodule /* top */