module btankmap(input [9:0] drawX, input [9:0] drawY, input [3:0] direction, output reg o); 

parameter DIAGH = 10'd8;
parameter DIAGV = 10'd8;

reg [9:0] sx;
reg [9:0] sy;

always @ (*)
begin
	sx = drawX;
	sy = drawY;
	//9x7 // basing default directions off of pressing D, moving clockwise
	if(direction == 4'd0) // right
	begin
		o = ((drawX < 10'd7 & drawY == 10'd0) | 
		(drawX < 10'd7 & drawY == 10'd1) | 
		(drawX > 10'd1 & drawX < 10'd5 & drawY == 10'd2) | 
		(drawX > 10'd1 & drawX < 10'd9 & drawY == 10'd3) | 
		(drawX > 10'd1 & drawX < 10'd5 & drawY == 10'd4) | 
		(drawX < 10'd7 & drawY == 10'd5) | 
		(drawX < 10'd7 & drawY == 10'd6)) ? 1'b1 : 1'b0;
	end
	else if(direction == 4'd4) // left
	begin
		o = ((drawX > 10'd1 & drawX < 10'd9 & drawY == 10'd0) | 
		(drawX > 10'd1 & drawX < 10'd9 & drawY == 10'd1) | 
		(drawX > 10'd3 & drawX < 10'd7 & drawY == 10'd2) | 
		(drawX < 10'd7 & drawY == 10'd3) | 
		(drawX > 10'd3 & drawX < 10'd7 & drawY == 10'd4) | 
		(drawX > 10'd1 & drawX < 10'd9 & drawY == 10'd5) | 
		(drawX > 10'd1 & drawX < 10'd9 & drawY == 10'd6)) ? 1'b1 : 1'b0;
	end
	else if(direction == 4'd2) // down
	begin
		o = (((drawX < 10'd2 | (drawX > 10'd4 & drawX < 10'd7)) & drawY == 10'd0) | 
		((drawX < 10'd2 | (drawX > 10'd4 & drawX < 10'd7)) & drawY == 10'd1) | 
		(drawX < 10'd7 & drawY == 10'd2) | 
		(drawX < 10'd7 & drawY == 10'd3) | 
		(drawX < 10'd7 & drawY == 10'd4) | 
		((drawX < 10'd2 | drawX == 10'd3 | (drawX > 10'd4 & drawX < 10'd7)) & drawY == 10'd5) | 
		((drawX < 10'd2 | drawX == 10'd3 | (drawX > 10'd4 & drawX < 10'd7)) & drawY == 10'd6) | 
		(drawX == 10'd3 & drawY == 10'd7) | 
		(drawX == 10'd3 & drawY == 10'd8)) ? 1'b1 : 1'b0;
	end
	else if(direction == 4'd6) //up
	begin
		o = ((drawX == 10'd3 & drawY == 10'd0) | 
		(drawX == 10'd3 & drawY == 10'd1) | 
		((drawX < 10'd2 | drawX == 10'd3 | (drawX > 10'd4 & drawX < 10'd7)) & drawY == 10'd2) | 
		((drawX < 10'd2 | drawX == 10'd3 | (drawX > 10'd4 & drawX < 10'd7)) & drawY == 10'd3) | 
		(drawX < 10'd7 & drawY == 10'd4) | 
		(drawX < 10'd7 & drawY == 10'd5) | 
		(drawX < 10'd7 & drawY == 10'd6) | 
		((drawX < 10'd2 | (drawX > 10'd4 & drawX < 10'd7)) & drawY == 10'd7) | 
		((drawX < 10'd2 | (drawX > 10'd4 & drawX < 10'd7)) & drawY == 10'd8)) ? 1'b1 : 1'b0;
	end
	else if(direction == 4'd7 || direction == 4'd1 || direction == 4'd3 || direction == 4'd5) // 8x8 diagonal
	begin
		case (direction)
			4'd7: begin sx = drawX;                   sy = drawY;                   end // northeast
			4'd1: begin sx = drawX;                   sy = (DIAGV - 10'd1) - drawY; end // southeast
			4'd3: begin sx = (DIAGH - 10'd1) - drawX; sy = (DIAGV - 10'd1) - drawY; end // southwest
			4'd5: begin sx = (DIAGH - 10'd1) - drawX; sy = drawY;                   end // northwest
			default: begin sx = drawX; sy = drawY; end
		endcase
		if(drawX < DIAGH && drawY < DIAGV)
			o = (((sx == 10'd3 | sx == 10'd4 | sx == 10'd7) & sy == 10'd0) |
			((((sx >= 10'd2) & (sx <= 10'd4)) | sx == 10'd6) & sy == 10'd1) |
			(((sx >= 10'd1) & (sx <= 10'd5)) & sy == 10'd2) |
			((sx < DIAGH) & sy == 10'd3) |
			((sx != 10'd2) & sy == 10'd4) |
			(((sx >= 10'd4) & (sx <= 10'd6)) & sy == 10'd5) |
			(((sx >= 10'd3) & (sx <= 10'd5)) & sy == 10'd6) |
			((sx == 10'd3 | sx == 10'd4) & sy == 10'd7)) ? 1'b1 : 1'b0;
		else
			o = 1'b0;
	end
	else
		o = 1'b0;
	end
	
	
	//9*10
	/*if(direction == 4'd3) //right
	begin
		o = ((drawX < 10'd7 & drawY == 10'd0) | 
		(drawX < 10'd7 & drawY == 10'd1) |
		(drawX > 10'd1 & drawX < 10'd6 & drawY == 10'd2) | 
		(drawX > 10'd1 & drawX < 10'd6 & drawY == 10'd3) | 
		(drawX > 10'd1 & drawX < 10'd11 & drawY == 10'd4) | 
		(drawX > 10'd1 & drawX < 10'd6 & drawY == 10'd5) | 
		(drawX > 10'd1 & drawX < 10'd6 & drawY == 10'd6) | 
		(drawX > 10'd1 & drawY == 10'd7) | 
		(drawX < 10'd7 & drawY == 10'd8) | 
		(drawX < 10'd7 & drawY == 10'd9)) ? 1'b1 : 1'b0;
	end
	else if(direction == 4'd2) // left
	begin
		o = ((drawX > 10'd2 & drawX < 10'd10 & drawY == 10'd0) | 
		(drawX > 10'd2 & drawX < 10'd10 & drawY == 10'd1) | 
		(drawX > 10'd3 & drawX < 10'd8 & drawY == 10'd2) | 
		(drawX > 10'd3 & drawX < 10'd8 & drawY == 10'd3) | 
		(drawX < 10'd8 & drawY == 10'd4) | 
		(drawX > 10'd3 & drawX < 10'd8 & drawY == 10'd5) | 
		(drawX > 10'd3 & drawX < 10'd8 & drawY == 10'd6) | 
		(drawX > 10'd2 & drawX < 10'd10 & drawY == 10'd7) | 
		(drawX > 10'd2 & drawX < 10'd10 & drawY == 10'd8)) ? 1'b1 : 1'b0;
	end
	else if(direction == 4'd0) // down
	begin
		o = (((drawX < 10'd2 | (drawX > 10'd6 & drawX < 10'd9)) & drawY == 10'd0) | 
		((drawX < 10'd2 | (drawX > 10'd6 & drawX < 10'd9)) & drawY == 10'd1) | 
		(drawX < 10'd9 & drawY == 10'd2) | 
		(drawX < 10'd9 & drawY == 10'd3) | 
		(drawX < 10'd9 & drawY == 10'd4) | 
		(drawX < 10'd9 & drawY == 10'd5) | 
		((drawX < 10'd2 | drawX == 10'd4 | (drawX > 10'd6 & drawX < 10'd9)) & drawY == 10'd6) | 
		(drawX == 10'd4 & drawY == 10'd7) | 
		(drawX == 10'd4 & drawY == 10'd8) | 
		(drawX == 10'd4 & drawY == 10'd9)) ? 1'b1 : 1'b0;
	end
	else if(direction == 4'd1) //up
	begin
		o = ((drawX == 10'd4 & drawY == 10'd0) | 
		(drawX == 10'd4 & drawY == 10'd1) | 
		(drawX == 10'd4 & drawY == 10'd2) | 
		((drawX < 10'd2 | drawX == 10'd4 | (drawX > 10'd6 & drawX < 10'd9)) & drawY == 10'd3) | 
		(drawX < 10'd9 & drawY == 10'd4) | 
		(drawX < 10'd9 & drawY == 10'd5) | 
		(drawX < 10'd9 & drawY == 10'd6) | 
		(drawX < 10'd9 & drawY == 10'd7) | 
		((drawX < 10'd2 | (drawX > 10'd6 & drawX < 10'd9)) & drawY == 10'd8) | 
		((drawX < 10'd2 | (drawX > 10'd6 & drawX < 10'd9)) & drawY == 10'd9)) ? 1'b1 : 1'b0;
	end*/
	
	//11*11
	/*if(KEY[0] == 1'b0) //right
	begin
		o = ((drawX < 10'd9 & drawY == 10'd0) | 
		(drawX < 10'd9 & drawY == 10'd1) | 
		(drawX < 10'd9 & drawY == 10'd2) | 
		(drawX > 10'd1 & drawX < 10'd7 & drawY == 10'd3) | 
		(drawX > 10'd1 & drawX < 10'd7 & drawY == 10'd4) | 
		(drawX > 10'd1 & drawX < 10'd12 & drawY == 10'd5) | 
		(drawX > 10'd1 & drawX < 10'd7 & drawY == 10'd6) | 
		(drawX > 10'd1 & drawX < 10'd7 & drawY == 10'd7) |   
		(drawX < 10'd9 & drawY == 10'd8) | 
		(drawX < 10'd9 & drawY == 10'd9) | 
		(drawX < 10'd9 & drawY == 10'd10)) ? 1'b1 : 1'b0;
	end
	else if(KEY[3] == 1'b0) // left
	begin
		o = ((drawX > 10'd2 & drawX < 10'd11 & drawY == 10'd0) | 
		(drawX > 10'd2 & drawX < 10'd11 & drawY == 10'd1) | 
		(drawX > 10'd2 & drawX < 10'd11 & drawY == 10'd2) | 
		(drawX > 10'd4 & drawX < 10'd9 & drawY == 10'd3) | 
		(drawX > 10'd4 & drawX < 10'd9 & drawY == 10'd4) | 
		(drawX < 10'd9 & drawY == 10'd5) | 
		(drawX > 10'd4 & drawX < 10'd9 & drawY == 10'd6) | 
		(drawX > 10'd4 & drawX < 10'd9 & drawY == 10'd7) |   
		(drawX > 10'd2 & drawX < 10'd11 & drawY == 10'd8) | 
		(drawX > 10'd2 & drawX < 10'd11 & drawY == 10'd9) | 
		(drawX > 10'd2 & drawX < 10'd11 & drawY == 10'd10)) ? 1'b1 : 1'b0;
			
	end
	else if(KEY[1] == 1'b0) // down
	begin
		o = (((drawX < 10'd3 | (drawX > 10'd7 & drawX < 10'd11)) & drawY == 10'd0) | 
		((drawX < 10'd3 | (drawX > 10'd7 & drawX < 10'd11)) & drawY == 10'd1) | 
		(drawX < 10'd11 & drawY == 10'd2) | 
		(drawX < 10'd11 & drawY == 10'd3) | 
		(drawX < 10'd11 & drawY == 10'd4) | 
		(drawX < 10'd11 & drawY == 10'd5) | 
		((drawX < 10'd3 | drawX == 10'd5 | (drawX > 10'd7 & drawX < 10'd11)) & drawY == 10'd6) | 
		((drawX < 10'd3 | drawX == 10'd5 | (drawX > 10'd7 & drawX < 10'd11)) & drawY == 10'd7) |   
		(drawX == 10'd5 & drawY == 10'd8) | 
		(drawX == 10'd5 & drawY == 10'd9) | 
		(drawX == 10'd5 & drawY == 10'd10)) ? 1'b1 : 1'b0;
	end
	else if(KEY[2] == 1'b0) //up
	begin
		o = ((drawX == 10'd5 & drawY == 10'd0) | 
		(drawX == 10'd5 & drawY == 10'd1) | 
		(drawX == 10'd5 & drawY == 10'd2) | 
		((drawX < 10'd3 | drawX == 10'd5 | (drawX > 10'd7 & drawX < 10'd11)) & drawY == 10'd3) | 
		((drawX < 10'd3 | drawX == 10'd5 | (drawX > 10'd7 & drawX < 10'd11)) & drawY == 10'd4) | 
		(drawX < 10'd11 & drawY == 10'd5) | 
		(drawX < 10'd11 & drawY == 10'd6) | 
		(drawX < 10'd11 & drawY == 10'd7) |   
		(drawX < 10'd11 & drawY == 10'd8) | 
		((drawX < 10'd3 | (drawX > 10'd7 & drawX < 10'd11)) & drawY == 10'd9) | 
		((drawX < 10'd3 | (drawX > 10'd7 & drawX < 10'd11)) & drawY == 10'd10)) ? 1'b1 : 1'b0;
	end*/

endmodule