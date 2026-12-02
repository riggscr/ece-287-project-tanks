module flagmap(input [9:0] drawX, input [9:0] drawY, output reg o);

always @ (*)
begin
	// 6x7 flag sprite (pole at x=1, 3px base at y=6, triangular pennant y=0..4)
	o = ((drawX == 10'd1 & drawY == 10'd0) |
	(drawX >= 10'd1 & drawX <= 10'd3 & drawY == 10'd1) |
	(drawX >= 10'd1 & drawX <= 10'd5 & drawY == 10'd2) |
	(drawX >= 10'd1 & drawX <= 10'd3 & drawY == 10'd3) |
	(drawX == 10'd1 & drawY == 10'd4) |
	(drawX == 10'd1 & drawY == 10'd5) |
	(drawX <= 10'd2 & drawY == 10'd6)) ? 1'b1 : 1'b0;
end

endmodule