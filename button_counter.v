module button_counter (
    input wire clk,         // System clock (27 MHz)
    input wire rst,         // Reset
    input wire btn1,        // Button BTN1 (release to trigger)
    input wire btn2,        // Button BTN2 (hold 1s to trigger)
    output reg [31:0] count, // Counter value
    output reg btn_event     // Button event signal
);
    reg [18:0] debounce_cnt; // Adjusted for 27 MHz
    reg btn1_state, btn1_prev;
    reg btn2_state;
    reg [24:0] timer;       // Adjusted for 27 MHz, 1s
    reg init_done;

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            debounce_cnt <= 0;
            btn1_state <= 0;
            btn1_prev <= 0;
            btn2_state <= 0;
            timer <= 0;
            count <= 0;
            init_done <= 0;
            btn_event <= 0;
        end else begin
            if (!init_done) begin
                init_done <= 1;
            end else begin
                // Debounce (10ms = 27M * 0.01 = 270,000 cycles)
                if (debounce_cnt == 270_000) begin
                    btn1_state <= btn1;
                    btn2_state <= btn2;
                    debounce_cnt <= 0;
                end else begin
                    debounce_cnt <= debounce_cnt + 1;
                end

                // Detect release edge for BTN1
                btn1_prev <= btn1_state;
                if (btn1_prev == 1 && btn1_state == 0) begin
                    count <= count + 1;
                    btn_event <= 1; // Signal BTN1 event
                end else if (btn2_state == 0 && timer == 25_000_000) begin
                    count <= count + 1;
                    timer <= 0;
                    btn_event <= 1; // Signal BTN2 event
                end else begin
                    btn_event <= 0;
                end

                // Timer for 1 second for BTN2
                if (btn2_state == 0) begin
                    timer <= timer + 1;
                end else begin
                    timer <= 0;
                end
            end
        end
    end
endmodule