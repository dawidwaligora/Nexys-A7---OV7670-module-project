module top(
	input wire CLK100MHz,
	
	output wire [3:0] VGA_R,
	output wire [3:0] VGA_G,
	output wire [3:0] VGA_B,
	
	output wire VGA_HS,
	output wire VGA_VS	
);

	reg [1:0] clk_div = 0;
	
	reg [9:0] pixel_x = 0;
	reg [9:0] pixel_y = 0;
	
	wire pixel_tick = (clk_div == 2'b11);
	
	always @(posedge CLK100MHz) begin 
		clk_div <= clk_div + 1'b1;
		
		if (pixel_tick) begin 
			
			if (pixel_x == 799) begin
				
				pixel_x <= 0;
				
				if (pixel_y == 524) 
					pixel_y <= 0;
				else
					pixel_y <= pixel_y + 1'b1;
				
			end					
		
			else begin
				
				pixel_x <= pixel_x + 1'b1;
				
			end	 
			
		end
		
	end	 
	
	assign VGA_HS = ~ ( pixel_x >= 656 && pixel_x < 752 );
	assign VGA_VS = ~ ( pixel_y >= 490 && pixel_y < 492 );
	
	wire video_on = ( pixel_x < 640 && pixel_y < 480);	   
	
	
	    // TEST CHATA DO WYSWIETLANIA CZEGOS!!!
    // =================================================
    // 3. Character generator - 5x7 font
    // =================================================

    function automatic [34:0] glyph;
        input [7:0] c;

        begin
            case (c)

                "A": glyph = {
                    5'b01110,
                    5'b10001,
                    5'b10001,
                    5'b11111,
                    5'b10001,
                    5'b10001,
                    5'b10001
                };

                "C": glyph = {
                    5'b01110,
                    5'b10001,
                    5'b10000,
                    5'b10000,
                    5'b10000,
                    5'b10001,
                    5'b01110
                };

                "D": glyph = {
                    5'b11110,
                    5'b10001,
                    5'b10001,
                    5'b10001,
                    5'b10001,
                    5'b10001,
                    5'b11110
                };

                "E": glyph = {
                    5'b11111,
                    5'b10000,
                    5'b10000,
                    5'b11110,
                    5'b10000,
                    5'b10000,
                    5'b11111
                };

                "F": glyph = {
                    5'b11111,
                    5'b10000,
                    5'b10000,
                    5'b11110,
                    5'b10000,
                    5'b10000,
                    5'b10000
                };

                "G": glyph = {
                    5'b01110,
                    5'b10001,
                    5'b10000,
                    5'b10111,
                    5'b10001,
                    5'b10001,
                    5'b01110
                };

                "N": glyph = {
                    5'b10001,
                    5'b11001,
                    5'b10101,
                    5'b10011,
                    5'b10001,
                    5'b10001,
                    5'b10001
                };

                "O": glyph = {
                    5'b01110,
                    5'b10001,
                    5'b10001,
                    5'b10001,
                    5'b10001,
                    5'b10001,
                    5'b01110
                };

                "P": glyph = {
                    5'b11110,
                    5'b10001,
                    5'b10001,
                    5'b11110,
                    5'b10000,
                    5'b10000,
                    5'b10000
                };

                "R": glyph = {
                    5'b11110,
                    5'b10001,
                    5'b10001,
                    5'b11110,
                    5'b10100,
                    5'b10010,
                    5'b10001
                };

                "T": glyph = {
                    5'b11111,
                    5'b00100,
                    5'b00100,
                    5'b00100,
                    5'b00100,
                    5'b00100,
                    5'b00100
                };

                "Y": glyph = {
                    5'b10001,
                    5'b10001,
                    5'b01010,
                    5'b00100,
                    5'b00100,
                    5'b00100,
                    5'b00100
                };

                default: glyph = 35'b0;

            endcase
        end
    endfunction


    // =================================================
    // 4. Text positioning
    // =================================================

    // Character size: 20x28 pixels
    // Character cell: 24x28 pixels

    localparam LINE1_X = 212;
    localparam LINE1_Y = 208;

    localparam LINE2_X = 200;
    localparam LINE2_Y = 248;

    reg [7:0] char_code;
    reg [3:0] char_index;

    reg [9:0] local_x;
    reg [9:0] local_y;

    reg [2:0] char_col;
    reg [2:0] char_row;

    reg [34:0] char_bitmap;
    reg text_on;

    always @(*) begin

        // Default values - prevent latches
        char_code   = 8'd0;
        char_index  = 4'd0;

        local_x     = 10'd0;
        local_y     = 10'd0;

        char_col    = 3'd0;
        char_row    = 3'd0;

        char_bitmap = 35'd0;
        text_on     = 1'b0;


        // -------- LINE 1: CONNECTED --------

        if (
            pixel_x >= LINE1_X &&
            pixel_x < LINE1_X + 216 &&
            pixel_y >= LINE1_Y &&
            pixel_y < LINE1_Y + 28
        ) begin

            local_x = pixel_x - LINE1_X;
            local_y = pixel_y - LINE1_Y;

            char_index = local_x / 24;

            char_col = (local_x % 24) / 4;
            char_row = local_y / 4;

            case (char_index)
                0: char_code = "C";
                1: char_code = "O";
                2: char_code = "N";
                3: char_code = "N";
                4: char_code = "E";
                5: char_code = "C";
                6: char_code = "T";
                7: char_code = "E";
                8: char_code = "D";
                default: char_code = 8'd0;
            endcase

            char_bitmap = glyph(char_code);

            // Check bitmap boundaries
            if (char_col < 5 && char_row < 7)
                text_on = char_bitmap[
                    34 - (char_row * 5 + char_col)
                ];
            else
                text_on = 1'b0;

        end


        // -------- LINE 2: FPGA READY --------

        else if (
            pixel_x >= LINE2_X &&
            pixel_x < LINE2_X + 240 &&
            pixel_y >= LINE2_Y &&
            pixel_y < LINE2_Y + 28
        ) begin

            local_x = pixel_x - LINE2_X;
            local_y = pixel_y - LINE2_Y;

            char_index = local_x / 24;

            char_col = (local_x % 24) / 4;
            char_row = local_y / 4;

            case (char_index)
                0: char_code = "F";
                1: char_code = "P";
                2: char_code = "G";
                3: char_code = "A";
                4: char_code = " ";
                5: char_code = "R";
                6: char_code = "E";
                7: char_code = "A";
                8: char_code = "D";
                9: char_code = "Y";
                default: char_code = 8'd0;
            endcase

            char_bitmap = glyph(char_code);

            // Check bitmap boundaries
            if (char_col < 5 && char_row < 7)
                text_on = char_bitmap[
                    34 - (char_row * 5 + char_col)
                ];
            else
                text_on = 1'b0;

        end

    end


    // =================================================
    // 5. RGB output
    // =================================================

    // Black background
    // Green text

    assign VGA_R = 4'h0;

    assign VGA_G =
        (video_on && text_on) ? 4'hF : 4'h0;

    assign VGA_B = 4'h0;

    // KONIEC TESTU CHATA!

endmodule