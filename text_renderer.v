module text_renderer(
    input wire [10:0] hpos,
    input wire [10:0] vpos,
    input wire [4:0] hour,
    input wire [5:0] minute,
    input wire [5:0] second,
    input wire [31:0] count,
    output reg [23:0] pixelColor
);
    // Font parameters - enlarged from 16x14 to 32x28
    localparam FONT_WIDTH = 32;
    localparam FONT_HEIGHT = 28;
    localparam TIME_TEXT_LEN = 8; // HH:MM:SS
    localparam COUNT_TEXT_LEN = 8; // 8 digits for count with leading zeros
    localparam TOTAL_TIME_WIDTH = FONT_WIDTH * TIME_TEXT_LEN;
    localparam TOTAL_COUNT_WIDTH = FONT_WIDTH * COUNT_TEXT_LEN;
    localparam TOTAL_WIDTH = (TOTAL_TIME_WIDTH > TOTAL_COUNT_WIDTH) ? TOTAL_TIME_WIDTH : TOTAL_COUNT_WIDTH;
    localparam TOTAL_HEIGHT = FONT_HEIGHT * 2; // Two lines: time and count
    localparam START_X = (720 - TOTAL_WIDTH) / 2;
    localparam START_Y = (480 - TOTAL_HEIGHT) / 2;

    // Character index and line selection
    wire [3:0] char_index = (hpos - START_X) / FONT_WIDTH;
    wire [4:0] font_row = (vpos - START_Y) % FONT_HEIGHT;
    wire [4:0] font_col = (hpos - START_X) % FONT_WIDTH;
    wire is_count_line = (vpos >= START_Y + FONT_HEIGHT && vpos < START_Y + TOTAL_HEIGHT);

    reg [3:0] digit;
    wire [31:0] bitmap;

    font_rom rom(
        .char(digit),
        .row(font_row),
        .bitmap(bitmap)
    );

    always @(*) begin
        if (vpos >= START_Y && vpos < START_Y + TOTAL_HEIGHT &&
            hpos >= START_X && hpos < START_X + TOTAL_WIDTH) begin
            if (!is_count_line) begin // Hiển thị thời gian (HH:MM:SS)
                case (char_index)
                    0: digit = hour / 10;
                    1: digit = hour % 10;
                    2: digit = 10; // ':'
                    3: digit = minute / 10;
                    4: digit = minute % 10;
                    5: digit = 10; // ':'
                    6: digit = second / 10;
                    7: digit = second % 10;
                    default: digit = 0;
                endcase
            end else begin // Hiển thị count (8 chữ số với leading zeros)
                case (char_index)
                    0: digit = (count / 10000000) % 10;
                    1: digit = (count / 1000000) % 10;
                    2: digit = (count / 100000) % 10;
                    3: digit = (count / 10000) % 10;
                    4: digit = (count / 1000) % 10;
                    5: digit = (count / 100) % 10;
                    6: digit = (count / 10) % 10;
                    7: digit = count % 10;
                    default: digit = 0;
                endcase
            end

            // Ensure font_col < FONT_WIDTH and font_row < FONT_HEIGHT
            if (font_col < FONT_WIDTH && font_row < FONT_HEIGHT) begin
                pixelColor = bitmap[31 - font_col] ? 24'hFFFFFF : 24'h00FFFF; // white on cyan background
            end else begin
                pixelColor = 24'h00FFFF; // cyan background
            end
        end else begin
            pixelColor = 24'h00FFFF; // cyan background
        end
    end
endmodule