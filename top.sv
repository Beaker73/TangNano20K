`include "rgbled.sv"
`include "screen.sv"

module top(
    input wire btn1,
    input wire btn2,
    input wire clk,
    output wire [5:0] leds,
    output wire ws2812,

    // HDMI
    output wire       tmds_clk_p,
    output wire       tmds_clk_n,
    output wire [2:0] tmds_data_p,
    output wire [2:0] tmds_data_n
);



    parameter ONE_SECOND = 27_000_000; // assuming a 27 MHz clock
    parameter SPEED0 = ONE_SECOND / 15;
    parameter SPEED1 = ONE_SECOND / 5;

    reg [24:0] ticks = 0;
    reg [24:0] speed = SPEED0;

    reg [2:0] led = 0;
    reg direction = 0;
    reg pulse = 0;

    always @(posedge clk) begin

        if( btn1 )
            speed <= SPEED0;
        if( btn2 )
            speed <= SPEED1;


        if (ticks >= speed - 1) begin
            ticks <= 0;
            pulse <= 1;
            if(direction == 0 && led == 1 && !direction)
                direction <= 1;
            else if(direction == 1 && led == 4)
                direction <= 0;
            
            if (direction)
                led <= led + 1;
            else
                led <= led - 1;

        end else begin
            ticks <= ticks + 1;
            pulse <= 0;
        end
    end

    // on this board an LED lights up when its pin is LOW
    assign leds[0] = ~(led == 0);
    assign leds[1] = ~(led == 1);
    assign leds[2] = ~(led == 2);
    assign leds[3] = ~(led == 3);
    assign leds[4] = ~(led == 4);
    assign leds[5] = ~(led == 5);

    reg [2:0] colorIndex = 0;
    reg [3:0] brightness = 0;

    always @(posedge clk) begin
        if(led == 0 && pulse) begin
            colorIndex <= colorIndex + 1; // auto wraps 7>0
            brightness <= 1;    
        end else if(led != 0 && pulse) begin
            brightness <= led + 1;
        end
    end

    wire [23:0] color;
    wire [7:0] b = { brightness, brightness };
    assign color = (colorIndex == 0) ? { b, 8'h00, 8'h00 } : // red
                   (colorIndex == 1) ? { 8'h00, b, 8'h00 } : // green
                   (colorIndex == 2) ? { 8'h00, 8'h00, b } : // blue
                   (colorIndex == 3) ? { b, b, 8'h00 } : // yellow
                   (colorIndex == 4) ? { b, 8'h00, b } : // magenta
                   (colorIndex == 5) ? { 8'h00, b, b } : // cyan
                   (colorIndex == 6) ? { b, b, b } : // white
                   24'h000000; // black

    rgbled rgbled_inst(
        .clk(clk),
        .WS2812(ws2812),
        .rgb(color),
        .cs(pulse)
    );

    screen screen_inst(
        .clk(clk),
        .borderColor (color),
        .tmds_clk_p(tmds_clk_p),
        .tmds_clk_n(tmds_clk_n),
        .tmds_d_p(tmds_data_p),
        .tmds_d_n(tmds_data_n)
    );

endmodule /* top */