module Blue_Tank(input rst, input clk,  input wire frame_done, input step_en, input [3:0] blue_dir_wire, output reg [9:0]blueX, output reg [9:0]blueY,
output reg [9:0]prev_BX, output reg [9:0]prev_BY, output wire[3:0] blue_direction, output wire erase);


reg [1:0] S;
reg [1:0] NS;

reg [3:0]blue_direction_reg;
assign blue_direction = blue_direction_reg;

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
		KEY_SEL: NS = MOVE;
		MOVE : NS = DONE;
		DONE :	if(step_en == 1'b1)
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
		prev_BX <= 10'd0;
		prev_BY <= 10'd0;
		blue_direction_reg <= 4'd3;
		erase_reg <= 1'b0;
	end
	else begin
		case(S)
			START:
				begin
					blueX <= 10'd5;
					blueY <= 10'd60;
					prev_BX <= 10'd0;
					prev_BY <= 10'd0;
					blue_direction_reg <= 4'd3;
					erase_reg <= 1'b0;
				end
			KEY_SEL: begin
				if(blue_dir_wire != 4'd0) begin
					erase_reg <= 1'b1;
					if(blue_dir_wire[0] == 1'b1)
						blue_direction_reg <= 4'd0;
					else if(blue_dir_wire[1] == 1'd1)
						blue_direction_reg <= 4'd1;
					else if(blue_dir_wire[2] == 1'd1)
						blue_direction_reg <= 4'd2;
					else if(blue_dir_wire[3] == 1'd1)
						blue_direction_reg <= 4'd3;
					end
				else 
					erase_reg <= 1'b0;
			end
			MOVE: begin
				case (blue_direction_reg)
						4'd0: //down
						begin
							prev_BX <= blueX;
							prev_BY <= blueY;							
							blueY <= (blueY < 10'd119) ? blueY + 1'b1 : blueY;
						end
						4'd1: //up
						begin
							prev_BX <= blueX;
							prev_BY <= blueY;
							blueY <= (blueY > 10'd0) ? blueY - 1'b1 : blueY;
						end
						4'd2: //left
						begin
							prev_BX <= blueX;
							prev_BY <= blueY;
							blueX <= (blueX > 10'd0) ? blueX - 1'b1 : blueX;
						end
						4'd3: //right
						begin
							prev_BX <= blueX;
							prev_BY <= blueY;
							blueX <= (blueX < 10'd159) ? blueX + 1'b1 : blueX;
						end
						//default:  erase_reg <= 1'b0;
					endcase
				end
				DONE: erase_reg <= 1'b0;
				default:  erase_reg <= 1'b0;
		endcase
	end
end



endmodule