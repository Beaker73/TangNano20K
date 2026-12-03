`default_nettype none

`include "../hdmi/raster.sv"
`include "../vdp/lowres_raster.sv"

`ifndef VDP_SV
`define VDP_SV

module vdp(
    input wire clk,     // 21.2 Mhz pixel clock
    input wire cs_vdp,  // 5.3 Mhz VDP clock (as chip select)

    // temporary passthrough until we have vdp registers and proper memory mapping
    input wire scanlines,

    // connection to RAM
    output wire [7:0] ram_page,
    output wire [12:0] ram_addr,
    output wire ram_read,
    output wire ram_write,
    input wire [7:0] ram_data_in,
    output wire [7:0] ram_data_out,

    // raster output
    output wire [9:0] x,
    output wire [9:0] y,
    output wire [23:0] rgb,
    output wire hsync,
    output wire vsync,
    output wire visible

);

    // highres raster for HDMI output
    raster raster(
        .clk(clk),  // pass 21.2 Mhz pixel clock
        .x(x),
        .y(y),
        .hsync(hsync),
        .vsync(vsync),
        .visible(visible)
    );

    // lowres raster for VDP input and conversion to highres HDMI output
    wire [8:0] low_x;
    wire [8:0] low_y;
    wire visible_low;
    lowres_raster lowres_raster(

        // settings
        .scanlines(scanlines),

        // highres input
        .clk(clk),
        .x(x),
        .y(y),
        .visible(visible),

        // lowres output
        .cs_vdp(cs_vdp),
        .low_x(low_x),
        .low_y(low_y),
        .visible_low(visible_low),

        // lowres input
        .low_rgb(low_x),
        
        // highres output
        .rgb(rgb)
    );


endmodule

`endif