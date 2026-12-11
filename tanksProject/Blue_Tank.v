module Blue_Tank(input rst, input clk,  input wire frame_done, input step_en_in_main, input game_reset, input [3:0] blue_dir_wire, input [9:0]redX, input [9:0]redY, input hit_reset, input rb_hit_blue, output reg [9:0]blueX, output reg [9:0]blueY,
output reg [9:0]prev_BX, output reg [9:0]prev_BY, output wire[3:0] blue_direction, output wire erase);



// frame_done is never used

reg [2:0] key_sel_counter; // cooldown timer for key_sel, controls tank spin


reg [1:0] S;
reg [1:0] NS;

reg [3:0]blue_direction_reg;
assign blue_direction = blue_direction_reg;


wire [7:0] left_wall_x, left_wall_y, left_wall_depth, left_wall_width;
wire [7:0] right_wall_x,  right_wall_y,  right_wall_depth,  right_wall_width;
wire [7:0] top_wall_x,    top_wall_y,    top_wall_depth,    top_wall_width;
wire [7:0] bottom_wall_x, bottom_wall_y, bottom_wall_depth, bottom_wall_width;

left_wall			lw(left_wall_x, left_wall_y, left_wall_depth, left_wall_width);
right_wall  rw(right_wall_x,  right_wall_y,  right_wall_depth,  right_wall_width);
top_wall    tw(top_wall_x,    top_wall_y,    top_wall_depth,    top_wall_width);
bottom_wall bw(bottom_wall_x, bottom_wall_y, bottom_wall_depth, bottom_wall_width);

reg [9:0] next_blueX;
reg [9:0] next_blueY;
always @ (*) begin
	next_blueX = blueX;
	next_blueY = blueY;
	case (blue_direction_reg)
		4'd0: next_blueX = blueX + 10'd1;                                    // right
		4'd1: begin next_blueX = blueX + 10'd1; next_blueY = blueY + 10'd1; end // southeast
		4'd2: next_blueY = blueY + 10'd1;                                    // down
		4'd3: begin next_blueX = blueX - 10'd1; next_blueY = blueY + 10'd1; end // southwest
		4'd4: next_blueX = blueX - 10'd1;                                    // left
		4'd5: begin next_blueX = blueX - 10'd1; next_blueY = blueY - 10'd1; end // northwest
		4'd6: next_blueY = blueY - 10'd1;                                    // up
		4'd7: begin next_blueX = blueX + 10'd1; next_blueY = blueY - 10'd1; end // northeast
		default: begin next_blueX = blueX; next_blueY = blueY; end
	endcase
end

wire barrier_hit;
wire barrier_outline_unused;
barriers blue_tank_barriers(.x(next_blueX), .y(next_blueY), .box_size(10'd8), .is_barrier(barrier_hit), .is_outline(barrier_outline_unused));


reg erase_reg;
assign erase = erase_reg;

parameter	
				START = 4'd0,
				KEY_SEL = 4'd1,
				MOVE = 4'd2,
				DONE = 4'd3;

always @ (posedge clk or negedge rst) begin
	if(rst == 1'b0)
		S <= START;
	else if(game_reset == 1'b1)
		S <= START;
	else
		S <= NS;
end

always @ (*) begin
	case(S)
		START: NS = DONE;
		KEY_SEL: begin
					if(blue_dir_wire != 4'd0)
						NS = MOVE;
					else
						NS = DONE;
		end
		MOVE : NS = DONE;
		DONE :	if(step_en_in_main == 1'b1)
				NS = KEY_SEL;
			else
				NS = DONE;
		default : NS = START;
	endcase
end

always @ (posedge clk or negedge rst) begin
	if(rst == 1'b0) begin
		blueX <= 10'd5;
		blueY <= 10'd60;
		prev_BX <= 10'd5;
		prev_BY <= 10'd60;
		blue_direction_reg <= 4'd0;
		key_sel_counter <= 3'd0;
		erase_reg <= 1'b0;
	end
	else if(game_reset == 1'b1) begin
		blueX <= 10'd5;
		blueY <= 10'd60;
		prev_BX <= 10'd5;
		prev_BY <= 10'd60;
		blue_direction_reg <= 4'd0;
		key_sel_counter <= 3'd0;
		erase_reg <= 1'b0;
	end
	else if(hit_reset == 1'b1)
	begin	
		blueX <= 10'd5;
		blueY <= 10'd60;
		prev_BX <= 10'd5;
		prev_BY <= 10'd60;
		blue_direction_reg <= 4'd0;
		key_sel_counter <= 3'd0;
		erase_reg <= 1'b0;
	end
	else begin
		case(S)
			START:
				begin
					blueX <= 10'd5;
					blueY <= 10'd60;
					prev_BX <= 10'd5;
					prev_BY <= 10'd60;
					blue_direction_reg <= 4'd0;
					key_sel_counter <= 3'd0;
					erase_reg <= 1'b0;
				end
			KEY_SEL: begin
				if(blue_dir_wire != 4'd0) begin
					erase_reg <= 1'b1;
					if(blue_dir_wire[3] || blue_dir_wire[2]) begin
						if(key_sel_counter == 3'd0) begin
							key_sel_counter <= 3'd4;
							if (blue_dir_wire[3]) // moving clockwise
							begin
								if(blue_direction_reg >= 4'd7)
									blue_direction_reg <= 4'd0;
								else
									blue_direction_reg <= blue_direction_reg + 4'd1;
							end
							else if(blue_dir_wire[2]) // moving counter-clockwise
							begin
								if(blue_direction_reg == 4'd0)
									blue_direction_reg <= 4'd7;
								else
									blue_direction_reg <= blue_direction_reg - 4'd1;
							end
						end
						else
							key_sel_counter <= key_sel_counter - 3'd1;
					end
					else begin
						key_sel_counter <= 3'd0;
					end
				end
				else begin
					erase_reg <= 1'b0;
					prev_BX <= blueX;
					prev_BY <= blueY;
					key_sel_counter <= 3'd0;
				end
				if(rb_hit_blue)
					if(blue_direction_reg >= 4'd7)
						blue_direction_reg <= 4'b0;
					else
						blue_direction_reg <= blue_direction_reg + 4'd1;
			end
			MOVE: begin
				if( (blue_dir_wire[1] == 1'b1) &&
					// Wall collisions
					(((blueX - left_wall_x) > 10'd2)    || (blue_direction_reg != 4'd4 && blue_direction_reg != 4'd3 && blue_direction_reg != 4'd5)) &&
					(((blueX + 10'd9) < right_wall_x)   || (blue_direction_reg != 4'd0 && blue_direction_reg != 4'd7 && blue_direction_reg != 4'd1)) &&
					(((blueY - top_wall_y) > 10'd2)     || (blue_direction_reg != 4'd6 && blue_direction_reg != 4'd7 && blue_direction_reg != 4'd5)) &&
					(((blueY + 10'd9) < bottom_wall_y)  || (blue_direction_reg != 4'd2 && blue_direction_reg != 4'd1 && blue_direction_reg != 4'd3)) &&
					// Red tank collisions
					!((blue_direction_reg == 4'd2) && ((blueY + 10'd10) > redY) && ((blueY + 10'd1) < (redY + 10'd9)) && ((blueX + 10'd9) > redX) && (blueX < (redX + 10'd9))) &&
					!((blue_direction_reg == 4'd6) && ((blueY - 10'd1) < (redY + 10'd9)) && ((blueY + 10'd8) > redY) && ((blueX + 10'd9) > redX) && (blueX < (redX + 10'd9))) &&
					!((blue_direction_reg == 4'd4) && ((blueX - 10'd1) < (redX + 10'd9)) && ((blueX + 10'd8) > redX) && ((blueY + 10'd9) > redY) && (blueY < (redY + 10'd9))) &&
					!((blue_direction_reg == 4'd0) && ((blueX + 10'd10) > redX) && ((blueX + 10'd1) < (redX + 10'd9)) && ((blueY + 10'd9) > redY) && (blueY < (redY + 10'd9))) &&
					!((blue_direction_reg == 4'd7) && ((blueX + 10'd10) > redX) && ((blueX + 10'd1) < (redX + 10'd9)) && ((blueY - 10'd1) < (redY + 10'd9)) && ((blueY + 10'd8) > redY)) &&
					!((blue_direction_reg == 4'd1) && ((blueX + 10'd10) > redX) && ((blueX + 10'd1) < (redX + 10'd9)) && ((blueY + 10'd10) > redY) && ((blueY + 10'd1) < (redY + 10'd9))) &&
					!((blue_direction_reg == 4'd3) && ((blueX - 10'd1) < (redX + 10'd9)) && ((blueX + 10'd8) > redX) && ((blueY + 10'd10) > redY) && ((blueY + 10'd1) < (redY + 10'd9))) &&
					!((blue_direction_reg == 4'd5) && ((blueX - 10'd1) < (redX + 10'd9)) && ((blueX + 10'd8) > redX) && ((blueY - 10'd1) < (redY + 10'd9)) && ((blueY + 10'd8) > redY)) &&
					// Barrier collisions
					!barrier_hit
				) begin
						case (blue_direction_reg) // default clockwise
									4'd2: //down
									begin
										prev_BX <= blueX;
										prev_BY <= blueY;							
										blueY <= blueY + 1'd1;
									end
									4'd6: //up
									begin
										prev_BX <= blueX;
										prev_BY <= blueY;
										blueY <= blueY - 1'd1;
									end
									4'd4: //left
									begin
										prev_BX <= blueX;
										prev_BY <= blueY;
										blueX <= blueX - 1'd1;
									end
									4'd0: //right
									begin
										prev_BX <= blueX;
										prev_BY <= blueY;
										blueX <= blueX + 1'd1;
									end
									4'd7: //northeast
									begin
										prev_BX <= blueX;
										prev_BY <= blueY;
										blueX <= blueX + 1'd1;
										blueY <= blueY - 1'd1;
									end
									4'd1: //southeast
									begin
										prev_BX <= blueX;
										prev_BY <= blueY;
										blueX <= blueX + 1'd1;
										blueY <= blueY + 1'd1;
									end
									4'd3: //southwest
									begin
										prev_BX <= blueX;
										prev_BY <= blueY;
										blueX <= blueX - 1'd1;
										blueY <= blueY + 1'd1;
									end
									4'd5: //northwest
									begin
										prev_BX <= blueX;
										prev_BY <= blueY;
										blueX <= blueX - 1'd1;
										blueY <= blueY - 1'd1;
									end
								endcase
					end
				else begin
					prev_BX <= blueX;
					prev_BY <= blueY;
				end
				end
				DONE:
				begin
					erase_reg <= 1'b0;					
				end
				default:  erase_reg <= 1'b0;
		endcase
	end
end



endmodule