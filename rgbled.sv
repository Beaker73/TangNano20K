`default_nettype none

`ifndef RGBLED_SV
`define RGBLED_SV

module rgbled(
    input clk, // 27 mhz
    input rst, // reset signal, sends #000000 to the LED
    input [23:0] rgb, // RGB color input
    output reg WS2812
);  

parameter WS2812_NUM 	= 0             ; // LED number of WS2812 (starts from 0)
parameter WS2812_WIDTH 	= 24            ; // WS2812 data bit width
parameter CLK_FRQ 	 	= 27_000_000    ; // CLK frequency (MHz)

// target 1250 ms > 34 cycles = 1259ns
parameter DELAY_1_HIGH 	= 19; // 550-850ns  >  703ns (19/27)
parameter DELAY_1_LOW 	= 15; // 450-750ns  >  555ns (15/27)
//                        34     950-1550ns > 1259ns (34/27)

parameter DELAY_0_HIGH 	= 10; // 200-500ns  >  370ns (10/27)
parameter DELAY_0_LOW 	= 24; // 650-950ns  >  888ns (24/27)
//                        34     950-1550ns > 1259ns (34/27)

parameter DELAY_RESET 	= (CLK_FRQ / 10) - 1; //0.1s reset time ＞50us

parameter STATE_NONE = 0;
parameter STATE_SEND_HIGH = 1;
parameter STATE_SEND_LOW = 2;
parameter STATE_TERMINATE = 3;

reg [1:0] state = 0;

// we will shift data to to MSB (<< 1) as we send each bit
// so bit 23 holds always the data we are sending
reg [23:0] data; // data to send
reg [23:0] display_rgb = 0; // the color currently being displayed on the LED

// the number of bits left to send
reg [4:0] bits_left;

// counter for timing delays
reg [31:0] counter;


always @(posedge clk) begin
    
    // reset state will send the reset signal to the LED
    // then send the 000000 color data to the LED
    if (rst) begin
        data <= 24'h000000;
        bits_left <= 24;
        state <= STATE_SEND_HIGH;
        counter <= 0;
    end

    if (state == STATE_NONE && rgb != display_rgb) begin
        // convert RGB to GRB and but in data buffer
        data <= { rgb[15:8], rgb[23:16], rgb[7:0] };
        display_rgb <= rgb; // update the color currently being displayed
        bits_left <= 24; // initialize bits left to send
        state <= STATE_SEND_HIGH;
        counter <= 0;
    end

    // sending HIGH
    if(state == STATE_SEND_HIGH) begin

        // sending high       
        WS2812 <= 1;
        
        if( counter == (data[23] ? DELAY_1_HIGH : DELAY_0_HIGH) - 1 ) begin
            state <= STATE_SEND_LOW; // next send low
            counter <= 0; // reset counter for next state
        end else begin
            counter <= counter + 1;
        end

    end

    if(state == STATE_SEND_LOW) begin

        // sending low
        WS2812 <= 0;

        // until delay has passed
        if(counter ==  (data[23] ? DELAY_1_LOW : DELAY_0_LOW) - 1 ) begin
            
            // no bits left? then go to terminate state (called reset in ws2812 protocol?)
            if(bits_left == 1) begin
                state <= STATE_TERMINATE;
            end else begin
                state <= STATE_SEND_HIGH;
            end
            counter <= 0;
            bits_left <= bits_left - 1; // decrement the number of bits left to send
            data <= data << 1; // shift data to get the next bit in position 23
        end else begin
            counter <= counter + 1;
        end
    end
    
    // terminate (reset) is just keeping low for the required duration
    if(state == STATE_TERMINATE) begin
        // sending reset signal
        WS2812 <= 0;
        if(counter >= DELAY_RESET - 1) begin
            state <= STATE_NONE;
            counter <= 0;
        end else begin
            counter <= counter + 1;
        end
    end


end

endmodule

`endif // RGBLED_SV