module Red_Tank(input rst, input clk, input frame_done, input step_en_in_main, input game_reset, input [3:0]red_dir_wire, input [9:0]blueX, input [9:0]blueY, input hit_reset, input bb_hit_red, output reg [9:0]redX, output reg [9:0]redY,
output reg [9:0]prev_RX, output reg [9:0]prev_RY, output wire [3:0] red_direction, output wire erase);



reg [2:0] key_sel_counter; // cooldown timer for key_sel, controls tank spin

reg [1:0] S;
reg [1:0] NS;

reg [3:0]red_direction_reg;
assign red_direction = red_direction_reg;

wire [7:0] left_wall_x,   left_wall_y,   left_wall_depth,   left_wall_width;
wire [7:0] right_wall_x,  right_wall_y,  right_wall_depth,  right_wall_width;
wire [7:0] top_wall_x,    top_wall_y,    top_wall_depth,    top_wall_width;
wire [7:0] bottom_wall_x, bottom_wall_y, bottom_wall_depth, bottom_wall_width;

left_wall   lw(left_wall_x,   left_wall_y,   left_wall_depth,   left_wall_width);
right_wall  rw(right_wall_x,  right_wall_y,  right_wall_depth,  right_wall_width);
top_wall    tw(top_wall_x,    top_wall_y,    top_wall_depth,    top_wall_width);
bottom_wall bw(bottom_wall_x, bottom_wall_y, bottom_wall_depth, bottom_wall_width);

reg [9:0] next_redX;
reg [9:0] next_redY;
always @ (*) begin
	next_redX = redX;
	next_redY = redY;
	case (red_direction_reg)
		4'd0: next_redX = redX + 10'd1;                                   // right
		4'd1: begin next_redX = redX + 10'd1; next_redY = redY + 10'd1; end // southeast
		4'd2: next_redY = redY + 10'd1;                                   // down
		4'd3: begin next_redX = redX - 10'd1; next_redY = redY + 10'd1; end // southwest
		4'd4: next_redX = redX - 10'd1;                                   // left
		4'd5: begin next_redX = redX - 10'd1; next_redY = redY - 10'd1; end // northwest
		4'd6: next_redY = redY - 10'd1;                                   // up
		4'd7: begin next_redX = redX + 10'd1; next_redY = redY - 10'd1; end // northeast
		default: begin next_redX = redX; next_redY = redY; end
	endcase
end

wire barrier_hit;
wire barrier_outline_unused;
barriers red_tank_barriers(.x(next_redX), .y(next_redY), .box_size(10'd8), .is_barrier(barrier_hit), .is_outline(barrier_outline_unused));


reg erase_reg;
assign erase = erase_reg;

parameter	
				START = 4'd0,
				KEY_SEL = 4'd1,
				MOVE = 4'd2,
				DONE = 4'd3;

always @ (posedge clk or negedge rst) begin
	if(rst == 1'b0)
		S <= DONE;
	else if(game_reset == 1'b1)
		S <= DONE;
	else
		S <= NS;
end

always @ (*) begin
	case(S)
		START: NS = DONE;
		KEY_SEL: begin
					if(red_dir_wire != 4'd0)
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
		redX <= 10'd140;
		redY <= 10'd60;
		prev_RX <= 10'd140;
		prev_RY <= 10'd60;
		red_direction_reg <= 4'd4;
		key_sel_counter <= 3'd0;
		erase_reg <= 1'b0;
	end
	else if(game_reset == 1'b1) begin
		redX <= 10'd140;
		redY <= 10'd60;
		prev_RX <= 10'd140;
		prev_RY <= 10'd60;
		red_direction_reg <= 4'd4;
		key_sel_counter <= 3'd0;
		erase_reg <= 1'b0;
	end
	else if(hit_reset == 1'b1)
	begin
		redX <= 10'd140;
		redY <= 10'd60;
		prev_RX <= 10'd140;
		prev_RY <= 10'd60;
		red_direction_reg <= 4'd4;
		key_sel_counter <= 3'd0;
		erase_reg <= 1'b0;
	end
	else begin
		case(S)
			START:
			begin
				redX <= 10'd140;
				redY <= 10'd60;
				prev_RX <= 10'd140;
				prev_RY <= 10'd60;
				red_direction_reg <= 4'd4;
				key_sel_counter <= 3'd0;
				erase_reg <= 1'b0;
			end
			KEY_SEL: begin
				if(red_dir_wire != 4'd0) begin
					erase_reg <= 1'b1;
					if(red_dir_wire[3] || red_dir_wire[2]) begin
						if(key_sel_counter == 3'd0) begin
							key_sel_counter <= 3'd4;
							if (red_dir_wire[3]) // moving clockwise
							begin
								if(red_direction_reg >= 4'd7)
									red_direction_reg <= 4'd0;
								else
									red_direction_reg <= red_direction_reg + 4'd1;
							end
							else if(red_dir_wire[2]) // moving counter-clockwise
							begin
								if(red_direction_reg == 4'd0)
									red_direction_reg <= 4'd7;
								else
									red_direction_reg <= red_direction_reg - 4'd1;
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
					prev_RX <= redX;
					prev_RY <= redY;
					key_sel_counter <= 3'd0;
				end
				if(bb_hit_red)
					if(red_direction_reg >= 4'd7)
						red_direction_reg <= 4'd0;
					else
						red_direction_reg <= red_direction_reg + 4'd1;
			end
			MOVE: begin
				if( (red_dir_wire[1] == 1'b1) &&
					// Wall collisions
					(((redX - left_wall_x) > 10'd2)    || (red_direction_reg != 4'd4 && red_direction_reg != 4'd3 && red_direction_reg != 4'd5)) &&
					(((redX + 10'd9) < right_wall_x)   || (red_direction_reg != 4'd0 && red_direction_reg != 4'd7 && red_direction_reg != 4'd1)) &&
					(((redY - top_wall_y) > 10'd2)     || (red_direction_reg != 4'd6 && red_direction_reg != 4'd7 && red_direction_reg != 4'd5)) &&
					(((redY + 10'd9) < bottom_wall_y)  || (red_direction_reg != 4'd2 && red_direction_reg != 4'd1 && red_direction_reg != 4'd3)) &&
					// Blue tank collisions
					!((red_direction_reg == 4'd2) && ((redY + 10'd10) > blueY) && ((redY + 10'd1) < (blueY + 10'd9)) && ((redX + 10'd9) > blueX) && (redX < (blueX + 10'd9))) &&
					!((red_direction_reg == 4'd6) && ((redY - 10'd1) < (blueY + 10'd9)) && ((redY + 10'd8) > blueY) && ((redX + 10'd9) > blueX) && (redX < (blueX + 10'd9))) &&
					!((red_direction_reg == 4'd4) && ((redX - 10'd1) < (blueX + 10'd9)) && ((redX + 10'd8) > blueX) && ((redY + 10'd9) > blueY) && (redY < (blueY + 10'd9))) &&
					!((red_direction_reg == 4'd0) && ((redX + 10'd10) > blueX) && ((redX + 10'd1) < (blueX + 10'd9)) && ((redY + 10'd9) > blueY) && (redY < (blueY + 10'd9))) &&
					!((red_direction_reg == 4'd7) && ((redX + 10'd10) > blueX) && ((redX + 10'd1) < (blueX + 10'd9)) && ((redY - 10'd1) < (blueY + 10'd9)) && ((redY + 10'd8) > blueY)) &&
					!((red_direction_reg == 4'd1) && ((redX + 10'd10) > blueX) && ((redX + 10'd1) < (blueX + 10'd9)) && ((redY + 10'd10) > blueY) && ((redY + 10'd1) < (blueY + 10'd9))) &&
					!((red_direction_reg == 4'd3) && ((redX - 10'd1) < (blueX + 10'd9)) && ((redX + 10'd8) > blueX) && ((redY + 10'd10) > blueY) && ((redY + 10'd1) < (blueY + 10'd9))) &&
					!((red_direction_reg == 4'd5) && ((redX - 10'd1) < (blueX + 10'd9)) && ((redX + 10'd8) > blueX) && ((redY - 10'd1) < (blueY + 10'd9)) && ((redY + 10'd8) > blueY)) &&
					// Barrier collisions
					!barrier_hit
				) begin
					case (red_direction_reg)
							4'd2: //down
							begin
								prev_RX <= redX;
								prev_RY <= redY;							
								redY <= redY + 1'd1;
							end
							4'd6: //up
							begin
								prev_RX <= redX;
								prev_RY <= redY;
								redY <= redY - 1'd1;
							end
							4'd4: //left
							begin
								prev_RX <= redX;
								prev_RY <= redY;
								redX <= redX - 1'd1;
							end
							4'd0: //right
							begin
								prev_RX <= redX;
								prev_RY <= redY;
								redX <= redX + 1'd1;
							end
							4'd7: //northeast
							begin
								prev_RX <= redX;
								prev_RY <= redY;
								redX <= redX + 1'd1;
								redY <= redY - 1'd1;
							end
							4'd1: //southeast
							begin
								prev_RX <= redX;
								prev_RY <= redY;
								redX <= redX + 1'd1;
								redY <= redY + 1'd1;
							end
							4'd3: //southwest
							begin
								prev_RX <= redX;
								prev_RY <= redY;
								redX <= redX - 1'd1;
								redY <= redY + 1'd1;
							end
							4'd5: //northwest
							begin
								prev_RX <= redX;
								prev_RY <= redY;
								redX <= redX - 1'd1;
								redY <= redY - 1'd1;
							end
						endcase
				end
				else begin
					prev_RX <= redX;
					prev_RY <= redY;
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