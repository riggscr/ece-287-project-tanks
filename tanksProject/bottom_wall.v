module bottom_wall(
	output reg [7:0] loc_x,
	output reg [7:0] loc_y,
	output reg [7:0] depth,
	output reg [7:0] width
);

	always @ (*) begin
		loc_x = 8'd0;
		loc_y = 8'd118;
		depth = 8'd2;
		width = 8'd159;
	end
endmodule