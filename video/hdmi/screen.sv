`default_nettype none

`ifndef SCREEN_SV
`define SCREEN_SV

`include "serializer.sv"
`include "raster.sv"
`include "pattern.sv"
`include "tmds.sv"

// Chapter 5, on the board: the test pattern from chapter 4, on a real monitor.
module screen (
    
    input  wire       clk_pixel,
    input  wire       clk_pixelData,
    input  wire       reset,

    // raster intput
    input  wire [9:0] x,
    input  wire [9:0] y,
    input  wire       hsync,
    input  wire       vsync,
    input  wire       visible,
    input  wire [23:0] rgb,

    // HDMI output signals
    output wire       tmds_clk_p,   // the four pairs of wires of the HDMI socket:
    output wire       tmds_clk_n,   // one for the pixel clock...
    output wire [2:0] tmds_d_p,     // ...and one for each color: blue, green, red
    output wire [2:0] tmds_d_n
);

    // Three encoders, one for each color. Between the pictures, the blue one
    // carries the two sync pulses, and the other two carry nothing.
    wire [9:0] blue_code;
    wire [9:0] green_code;
    wire [9:0] red_code;

    tmds blue_encoder (
        .clk     (clk_pixel),
        .data    (rgb[7:0]),
        .control ({vsync, hsync}),
        .visible (visible),
        .code    (blue_code)
    );

    tmds green_encoder (
        .clk     (clk_pixel),
        .data    (rgb[15:8]),
        .control (2'b00),
        .visible (visible),
        .code    (green_code)
    );

    tmds red_encoder (
        .clk     (clk_pixel),
        .data    (rgb[23:16]),
        .control (2'b00),
        .visible (visible),
        .code    (red_code)
    );

    // Three serializers: ten bits in, one wire out.
    wire [2:0] serial;

    serializer blue_serializer (
        .pixel_clk (clk_pixel),
        .fast_clk  (clk_pixelData),
        .reset     (reset),
        .code      (blue_code),
        .serial    (serial[0])
    );

    serializer green_serializer (
        .pixel_clk (clk_pixel),
        .fast_clk  (clk_pixelData),
        .reset     (reset),
        .code      (green_code),
        .serial    (serial[1])
    );

    serializer red_serializer (
        .pixel_clk (clk_pixel),
        .fast_clk  (clk_pixelData),
        .reset     (reset),
        .code      (red_code),
        .serial    (serial[2])
    );

    // Four pairs of pins. Each pair carries one signal and its opposite.
    // TLVDS_OBUF is the part of the chip that drives such a pair.
    TLVDS_OBUF blue_pair  (.I(serial[0]), .O(tmds_d_p[0]), .OB(tmds_d_n[0]));
    TLVDS_OBUF green_pair (.I(serial[1]), .O(tmds_d_p[1]), .OB(tmds_d_n[1]));
    TLVDS_OBUF red_pair   (.I(serial[2]), .O(tmds_d_p[2]), .OB(tmds_d_n[2]));
    TLVDS_OBUF clock_pair (.I(clk_pixel), .O(tmds_clk_p),  .OB(tmds_clk_n));
endmodule

`endif // SCREEN_SV