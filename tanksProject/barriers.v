module barriers(
	input [9:0] x,
	input [9:0] y,
	input [9:0] box_size,   // 10'd0 for 1x1 pixel/bullet, 10'd8 for 9x9 tank
	output wire is_barrier, // 1 if box [x..x+box_size, y..y+box_size] overlaps any barrier
	output wire is_outline  // 1 if pixel (x, y) is on the 1px dark outline of any barrier
);

// 7 symmetric rectangular barriers inside the playfield (x: 2..157, y: 13..117)
localparam [9:0]
	B0_X1 = 10'd66,  B0_X2 = 10'd93,  B0_Y1 = 10'd24,  B0_Y2 = 10'd29,  // Top bar (28x6)
	B1_X1 = 10'd66,  B1_X2 = 10'd93,  B1_Y1 = 10'd101, B1_Y2 = 10'd106, // Bottom bar (28x6)
	B2_X1 = 10'd65,  B2_X2 = 10'd94,  B2_Y1 = 10'd52,  B2_Y2 = 10'd78,  // Center block (30x27)
	B3_X1 = 10'd34,  B3_X2 = 10'd44,  B3_Y1 = 10'd35,  B3_Y2 = 10'd45,  // Top-left block (11x11)
	B4_X1 = 10'd115, B4_X2 = 10'd125, B4_Y1 = 10'd35,  B4_Y2 = 10'd45,  // Top-right block (11x11)
	B5_X1 = 10'd34,  B5_X2 = 10'd44,  B5_Y1 = 10'd85,  B5_Y2 = 10'd95,  // Bottom-left block (11x11)
	B6_X1 = 10'd115, B6_X2 = 10'd125, B6_Y1 = 10'd85,  B6_Y2 = 10'd95;  // Bottom-right block (11x11)

wire hit0 = ((x + box_size) >= B0_X1) && (x <= B0_X2) && ((y + box_size) >= B0_Y1) && (y <= B0_Y2);
wire hit1 = ((x + box_size) >= B1_X1) && (x <= B1_X2) && ((y + box_size) >= B1_Y1) && (y <= B1_Y2);
wire hit2 = ((x + box_size) >= B2_X1) && (x <= B2_X2) && ((y + box_size) >= B2_Y1) && (y <= B2_Y2);
wire hit3 = ((x + box_size) >= B3_X1) && (x <= B3_X2) && ((y + box_size) >= B3_Y1) && (y <= B3_Y2);
wire hit4 = ((x + box_size) >= B4_X1) && (x <= B4_X2) && ((y + box_size) >= B4_Y1) && (y <= B4_Y2);
wire hit5 = ((x + box_size) >= B5_X1) && (x <= B5_X2) && ((y + box_size) >= B5_Y1) && (y <= B5_Y2);
wire hit6 = ((x + box_size) >= B6_X1) && (x <= B6_X2) && ((y + box_size) >= B6_Y1) && (y <= B6_Y2);

assign is_barrier = hit0 || hit1 || hit2 || hit3 || hit4 || hit5 || hit6;

wire out0 = (x >= B0_X1 && x <= B0_X2 && y >= B0_Y1 && y <= B0_Y2) && (x == B0_X1 || x == B0_X2 || y == B0_Y1 || y == B0_Y2);
wire out1 = (x >= B1_X1 && x <= B1_X2 && y >= B1_Y1 && y <= B1_Y2) && (x == B1_X1 || x == B1_X2 || y == B1_Y1 || y == B1_Y2);
wire out2 = (x >= B2_X1 && x <= B2_X2 && y >= B2_Y1 && y <= B2_Y2) && (x == B2_X1 || x == B2_X2 || y == B2_Y1 || y == B2_Y2);
wire out3 = (x >= B3_X1 && x <= B3_X2 && y >= B3_Y1 && y <= B3_Y2) && (x == B3_X1 || x == B3_X2 || y == B3_Y1 || y == B3_Y2);
wire out4 = (x >= B4_X1 && x <= B4_X2 && y >= B4_Y1 && y <= B4_Y2) && (x == B4_X1 || x == B4_X2 || y == B4_Y1 || y == B4_Y2);
wire out5 = (x >= B5_X1 && x <= B5_X2 && y >= B5_Y1 && y <= B5_Y2) && (x == B5_X1 || x == B5_X2 || y == B5_Y1 || y == B5_Y2);
wire out6 = (x >= B6_X1 && x <= B6_X2 && y >= B6_Y1 && y <= B6_Y2) && (x == B6_X1 || x == B6_X2 || y == B6_Y1 || y == B6_Y2);

assign is_outline = out0 || out1 || out2 || out3 || out4 || out5 || out6;

endmodule
