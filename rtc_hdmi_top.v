module rtc_hdmi_top (
    input wire crystalCLK,      // System clock (27 MHz)
    input wire btn1,            // Button BTN1 (release to trigger)
    input wire btn2,            // Button BTN2 (hold 1s to trigger)
    output wire [2:0] tmdsChannel_p,   // HDMI data positive
    output wire tmdsClockChannel_p,    // HDMI clock positive
    output wire [2:0] tmdsChannel_n,   // HDMI data negative
    output wire tmdsClockChannel_n,    // HDMI clock negative
    output wire led1,           // LED1 (blinks every second)
    output wire led2            // LED2 (blinks on button events)
);
    wire multiplierClkOut;
    wire signed [10:0] verticalPix;
    wire signed [11:0] horizontalPix;
    wire [23:0] currentPixel;
    wire [4:0] hour;
    wire [5:0] minute, second;
    wire [31:0] count;
    wire btn_event;             // Button event signal
    reg led1_reg = 0;           // Initialize LED1
    reg led2_reg = 0;           // Initialize LED2
    reg [5:0] prev_second = 0;  // Track full second value

    // Assign LED outputs (active-low)
    assign led1 = ~led1_reg;    // Invert for active-low LEDs
    assign led2 = ~led2_reg;

    // PLL for HDMI clock (27 MHz to 135 MHz for 720p/60Hz)
    Gowin_PLLVR clock_5x (
        .clkout(multiplierClkOut), // 135 MHz
        .clkin(crystalCLK)         // 27 MHz
    );

    // HDMI transmitter
    hdmi_tx video_transmitter (
        .pixelClock(crystalCLK),
        .serialClock(multiplierClkOut),
        .redByte(currentPixel[23:16]),
        .greenByte(currentPixel[15:8]),
        .blueByte(currentPixel[7:0]),
        .hPosCounter(horizontalPix),
        .vPosCounter(verticalPix),
        .tmds_clk_p(tmdsClockChannel_p),
        .tmds_clk_n(tmdsClockChannel_n),
        .tmds_data_p(tmdsChannel_p),
        .tmds_data_n(tmdsChannel_n)
    );

    // Instantiate RTC counter
    rtc_counter clock_unit (
        .clk(crystalCLK),
        .rst(1'b0),
        .hour(hour),
        .minute(minute),
        .second(second)
    );

    // Instantiate button counter
    button_counter counter_unit (
        .clk(crystalCLK),
        .rst(1'b0),
        .btn1(btn1),
        .btn2(btn2),
        .count(count),
        .btn_event(btn_event)
    );

    // Text renderer
    text_renderer renderer (
        .hpos(horizontalPix),
        .vpos(verticalPix),
        .hour(hour),
        .minute(minute),
        .second(second),
        .count(count),
        .pixelColor(currentPixel)
    );

    // LED control logic
    always @(posedge crystalCLK) begin
        // LED1: Blink every second
        prev_second <= second; // Track full second value
        if (second != prev_second) begin
            led1_reg <= ~led1_reg; // Toggle LED1 every second
        end

        // LED2: Blink on button events
        if (btn_event) begin
            led2_reg <= ~led2_reg; // Toggle LED2
        end
    end
endmodule