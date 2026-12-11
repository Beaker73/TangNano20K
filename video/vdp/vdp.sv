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
    wire [9:0] x_predelayed;
    wire [9:0] y_predelayed;
    wire visible_predelayed;
    wire hsync_predelayed;
    wire vsync_predelayed;
    raster raster(
        .clk(clk),  // pass 21.2 Mhz pixel clock
        .x(x_predelayed),
        .y(y_predelayed),
        .hsync(hsync_predelayed),
        .vsync(vsync_predelayed),
        .visible(visible_predelayed)
    );

    // lowres raster for VDP input and conversion to highres HDMI output
    wire [8:0] low_x;
    wire [8:0] low_y;
    wire visible_low;
    reg [7:0] low_rgb;
    lowres_raster lowres_raster(

        // settings
        .scanlines(scanlines),

        // highres input
        .clk(clk),
        .x(x_predelayed),
        .y(y_predelayed),
        .visible(visible_predelayed),
        .hsync(hsync_predelayed),
        .vsync(vsync_predelayed),

        // lowres output
        .cs_vdp(cs_vdp),
        .low_x(low_x),
        .low_y(low_y),
        .visible_low(visible_low),

        // lowres input
        .low_rgb(low_rgb),
        
        // highres output
        .x_delayed(x),
        .y_delayed(y),
        .visible_delayed(visible),
        .hsync_delayed(hsync),
        .vsync_delayed(vsync),
        .rgb(rgb)
    );

    always @(posedge cs_vdp) begin: color
        if(low_y < 20 || low_y >= 220 )
            low_rgb <= 8'b0000101;
        else if(low_x < 32 || low_x >= 256 + 32)
            low_rgb <= 8'b0000101;
        else
            low_rgb <= low_x - 32;
    end


endmodule

`endif