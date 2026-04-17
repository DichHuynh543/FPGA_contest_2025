`timescale 1ns / 1ns

module tb_rtc_hdmi_top;

    // Parameters
    parameter CLK_PERIOD = 37.037; // 27 MHz (1/27e6 * 1e9 ns)
    parameter PIXEL_CLK_PERIOD = 39.370; // ~25.38 MHz (1/25.38e6 * 1e9 ns)
    parameter SERIAL_CLK_PERIOD = 3.937; // ~253.8 MHz (1/253.8e6 * 1e9 ns)

    // Testbench signals
    reg tb_crystalCLK;
    reg tb_btn1;
    reg tb_btn2;
    wire [2:0] tb_tmdsChannel_p;
    wire tb_tmdsClockChannel_p;
    wire [2:0] tb_tmdsChannel_n;
    wire tb_tmdsClockChannel_n;
    wire tb_led1;
    wire tb_led2;

    // Clock generation
    initial begin
        tb_crystalCLK = 0;
        forever #(CLK_PERIOD / 2) tb_crystalCLK = ~tb_crystalCLK;
    end

    // Stimulus and test
    initial begin
        // Initialize inputs
        tb_btn1 = 1; // Inactive (assume active-low or edge-triggered)
        tb_btn2 = 1;

        // Reset and initial state
        #100;
        $display("Test started at %t", $time);

        // Test 1: Verify initial time and LED state
        check_initial_state;

        // Test 2: Simulate time progression to 11:04 AM
        simulate_time_progression;

        // Test 3: Simulate button events
        simulate_button_events;

        // End simulation
        #1000 $finish;
    end

    // Task to check initial state
    task check_initial_state;
        begin
            #50;
            $display("Checking initial state at %t: led1=%b, led2=%b", $time, tb_led1, tb_led2);
            if (tb_led1 !== 1) $display("ERROR: LED1 should be off initially");
            if (tb_led2 !== 1) $display("ERROR: LED2 should be off initially");
        end
    endtask

    // Task to simulate time progression to 11:04 AM (07/22/2025)
    task simulate_time_progression;
        begin
            #100;
            $display("Simulating time progression to 11:04 AM at %t", $time);
            // Assume rtc_counter starts from 00:00:00 and advances
            // Wait for ~11 hours (39600 seconds), scaled by clock ratio
            #((39600 * PIXEL_CLK_PERIOD) * 1e3); // Approximate with pixelClock
            $display("Time should be ~11:04:00, led1 should toggle at %t", $time);
            if (tb_led1 !== 0) $display("ERROR: LED1 should toggle every second");
        end
    endtask

    // Task to simulate button events
    task simulate_button_events;
        begin
            #100;
            $display("Simulating button events at %t", $time);
            // Simulate btn1 release (active edge)
            tb_btn1 = 0; #50 tb_btn1 = 1;
            #100;
            $display("btn1 released, led2 should toggle at %t: led2=%b", $time, tb_led2);
            if (tb_led2 !== 0) $display("ERROR: LED2 should toggle on btn1 event");

            // Simulate btn2 hold for 1 second
            tb_btn2 = 0; #(1000 / CLK_PERIOD) tb_btn2 = 1;
            #100;
            $display("btn2 held for 1s, led2 should toggle again at %t: led2=%b", $time, tb_led2);
            if (tb_led2 !== 1) $display("ERROR: LED2 should toggle on btn2 event");
        end
    endtask

    // Instantiate the top module
    rtc_hdmi_top uut (
        .crystalCLK(tb_crystalCLK),
        .btn1(tb_btn1),
        .btn2(tb_btn2),
        .tmdsChannel_p(tb_tmdsChannel_p),
        .tmdsClockChannel_p(tb_tmdsClockChannel_p),
        .tmdsChannel_n(tb_tmdsChannel_n),
        .tmdsClockChannel_n(tb_tmdsClockChannel_n),
        .led1(tb_led1),
        .led2(tb_led2)
    );

    // Monitor signals
    initial begin
        $monitor("Time=%t, crystalCLK=%b, btn1=%b, btn2=%b, led1=%b, led2=%b",
                 $time, tb_crystalCLK, tb_btn1, tb_btn2, tb_led1, tb_led2);
    end

endmodule