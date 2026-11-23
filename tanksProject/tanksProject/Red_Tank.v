module Red_Tank(input rst, input clk, input frame_done, input step_en_in_main, input [3:0]red_dir_wire, input [9:0]blueX, input [9:0]blueY, output reg [9:0]redX, output reg [9:0]redY,
output reg [9:0]prev_RX, output reg [9:0]prev_RY, output wire [3:0] red_direction, output wire erase);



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
		prev_RX <= 10'd0;
		prev_RY <= 10'd0;
		red_direction_reg <= 4'd2;
		erase_reg <= 1'b0;
	end
	else begin
		case(S)
			START:
			begin
				redX <= 10'd5;
				redY <= 10'd60;
				prev_RX <= 10'd0;
				prev_RY <= 10'd0;
				red_direction_reg <= 4'd2;
				erase_reg <= 1'b0;
			end
			KEY_SEL: begin
				if(red_dir_wire != 4'd0) begin
					erase_reg <= 1'b1;
					if(red_dir_wire[0] == 1'b1)
						red_direction_reg <= 4'd0;
					else if(red_dir_wire[1] == 1'd1)
						red_direction_reg <= 4'd1;
					else if(red_dir_wire[2] == 1'd1)
						red_direction_reg <= 4'd2;
					else if(red_dir_wire[3] == 1'd1)
						red_direction_reg <= 4'd3;
				end
				else
					erase_reg <= 1'b0;
			end
			MOVE: begin
				if( // Wall collisions
					(((redX - left_wall_x) > 10'd2)    || (red_direction_reg != 4'd2)) &&
					(((redX + 10'd9) < right_wall_x)   || (red_direction_reg != 4'd3)) &&
					(((redY - top_wall_y) > 10'd2)     || (red_direction_reg != 4'd1)) &&
					(((redY + 10'd9) < bottom_wall_y)  || (red_direction_reg != 4'd0)) &&
					// Blue tank collisions
					!((red_direction_reg == 4'd0) && ((redY + 10'd10) > blueY) && ((redY + 10'd1) < (blueY + 10'd9)) && ((redX + 10'd9) > blueX) && (redX < (blueX + 10'd9))) &&
					!((red_direction_reg == 4'd1) && ((redY - 10'd1) < (blueY + 10'd9)) && ((redY + 10'd8) > blueY) && ((redX + 10'd9) > blueX) && (redX < (blueX + 10'd9))) &&
					!((red_direction_reg == 4'd2) && ((redX - 10'd1) < (blueX + 10'd9)) && ((redX + 10'd8) > blueX) && ((redY + 10'd9) > blueY) && (redY < (blueY + 10'd9))) &&
					!((red_direction_reg == 4'd3) && ((redX + 10'd10) > blueX) && ((redX + 10'd1) < (blueX + 10'd9)) && ((redY + 10'd9) > blueY) && (redY < (blueY + 10'd9)))
				) begin
					case (red_direction_reg)
							4'd0: //down
							begin
								prev_RX <= redX;
								prev_RY <= redY;							
								redY <= redY + 1'd1;
							end
							4'd1: //up
							begin
								prev_RX <= redX;
								prev_RY <= redY;
								redY <= redY - 1'd1;
							end
							4'd2: //left
							begin
								prev_RX <= redX;
								prev_RY <= redY;
								redX <= redX - 1'd1;
							end
							4'd3: //right
							begin
								prev_RX <= redX;
								prev_RY <= redY;
								redX <= redX + 1'd1;
							end
						endcase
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