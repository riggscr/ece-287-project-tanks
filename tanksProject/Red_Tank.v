module Red_Tank(input rst, input clk, input frame_done, input step_en, input [3:0]red_dir_wire, output reg [9:0]redX, output reg [9:0]redY,
output reg [9:0]prev_RX, output reg [9:0]prev_RY, output wire [3:0] red_direction, output wire erase);



reg [1:0] S;
reg [1:0] NS;

reg [3:0]red_direction_reg;
assign red_direction = red_direction_reg;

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
				case (red_direction_reg)
						4'd0: //down
						begin
							prev_RX <= redX;
							prev_RY <= redY;							
							redY <= (redY < 10'd119) ? redY + 1'b1 : redY;
						end
						4'd1: //up
						begin
							prev_RX <= redX;
							prev_RY <= redY;
							redY <= (redY > 10'd0) ? redY - 1'b1 : redY;
						end
						4'd2: //left
						begin
							prev_RX <= redX;
							prev_RY <= redY;
							redX <= (redX > 10'd0) ? redX - 1'b1 : redX;
						end
						4'd3: //right
						begin
							prev_RX <= redX;
							prev_RY <= redY;
							redX <= (redX < 10'd159) ? redX + 1'b1 : redX;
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