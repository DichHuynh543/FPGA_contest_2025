module rtc_counter(
    input wire clk,
    input wire rst,
    output reg [4:0] hour = 0,
    output reg [5:0] minute = 0,
    output reg [5:0] second = 0
);
    reg [24:0] clk_div = 0;

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            clk_div <= 0;
            second <= 0;
            minute <= 0;
            hour <= 0;
        end else begin
            clk_div <= clk_div + 1;
            if (clk_div == 27_000_000 - 1) begin
                clk_div <= 0;
                if (second == 59) begin
                    second <= 0;
                    if (minute == 59) begin
                        minute <= 0;
                        if (hour == 23) hour <= 0;
                        else hour <= hour + 1;
                    end else minute <= minute + 1;
                end else second <= second + 1;
            end
        end
    end
endmodule