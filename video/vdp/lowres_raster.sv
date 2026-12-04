`default_nettype none

`ifndef LOWRES_RASTER_SV
`define LOWRES_RASTER_SV

module lowres_raster(

    // settings
    input wire scanlines,

    // highres position input
    input wire clk,
    input wire [9:0] x, // runs from 0 to 799
    input wire [9:0] y, // runs from 0 to 524
    input wire visible, // set when in range of 0-639 and 0-479
    input wire hsync,
    input wire vsync,

    // lowres position output
    input wire cs_vdp,
    output reg [8:0] low_x, // runs from 0 to 399
    output reg [8:0] low_y, // runs from 0 to 262
    output reg visible_low, // set when in range of 0-255 and 0-199

    // lowres pixel input
    input wire [7:0] low_rgb,

    // highres pixel output
    output reg [9:0] x_delayed,
    output reg [9:0] y_delayed,
    output reg visible_delayed,
    output reg hsync_delayed,
    output reg vsync_delayed,
    output reg [23:0] rgb
);

    // lowres pixel buffer
    reg [7:0] buffer_rgb [0:399];
    reg [9:0] x_delayed_r[0:3];
    reg [9:0] y_delayed_r[0:3];
    reg visible_delayed_r[0:3];
    reg hsync_r[0:3];
    reg vsync_r[0:3];

    // lowres position output
    always @(posedge clk) begin

        x_delayed_r[x[1:0]] <= x;
        y_delayed_r[x[1:0]] <= y;
        visible_delayed_r[x[1:0]] <= visible;
        hsync_r[x[1:0]] <= hsync;
        vsync_r[x[1:0]] <= vsync;

        if(cs_vdp) begin: cs

            reg [8:0] tx;
            tx = { 1'b0, x[9:2] } + ( y[0] ? 9'd200 : 9'd0 );

            low_x <= tx;
            low_y <= y[9:1];

            // 320 x 240 is visible range
            visible_low <= tx < 320 && y[9:6] === 4'b0000;

            buffer_rgb[tx] <= low_rgb;
        end
    end

    // highres pixel output
    always @(posedge clk) begin

        rgb <= to_full_rgb( buffer_rgb[x[9:1]], scanlines && y[0] );
        x_delayed <= x_delayed_r[x[1:0]];
        y_delayed <= y_delayed_r[x[1:0]];
        visible_delayed <= visible_delayed_r[x[1:0]];
        hsync_delayed <= hsync_r[x[1:0]];
        vsync_delayed <= vsync_r[x[1:0]];

    end

    function [23:0] to_full_rgb;
        input [7:0] rgb;
        input dim;

        begin
            if(dim)
                to_full_rgb = {
                    { 1'b0, rgb[7:5], rgb[7:5], rgb[7] },
                    { 1'b0, rgb[4:2], rgb[4:2], rgb[4] },
                    { 1'b0, rgb[1:0], rgb[1:0], rgb[1:0], rgb[1] }
                };
            else
                to_full_rgb = {
                    rgb[7:5], rgb[7:5], rgb[7:6],
                    rgb[4:2], rgb[4:2], rgb[4:3],
                    rgb[1:0], rgb[1:0], rgb[1:0], rgb[1:0]
                };
        end
endfunction

endmodule // lowres_raster

`endif  // LOWRES_RASTER_SV