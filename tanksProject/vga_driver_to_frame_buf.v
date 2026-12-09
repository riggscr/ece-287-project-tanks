module vga_driver_to_frame_buf	(
    	//////////// ADC //////////
	//output		          		ADC_CONVST,
	//output		          		ADC_DIN,
	//input 		          		ADC_DOUT,
	//output		          		ADC_SCLK,

	//////////// Audio //////////
	//input 		          		AUD_ADCDAT,
	//inout 		          		AUD_ADCLRCK,
	//inout 		          		AUD_BCLK,
	//output		          		AUD_DACDAT,
	//inout 		          		AUD_DACLRCK,
	//output		          		AUD_XCK,

	//////////// CLOCK //////////
	//input 		          		CLOCK2_50,
	//input 		          		CLOCK3_50,
	//input 		          		CLOCK4_50,
	input 		          		CLOCK_50,

	//////////// SDRAM //////////
	//output		    [12:0]		DRAM_ADDR,
	//output		     [1:0]		DRAM_BA,
	//output		          		DRAM_CAS_N,
	//output		          		DRAM_CKE,
	//output		          		DRAM_CLK,
	//output		          		DRAM_CS_N,
	//inout 		    [15:0]		DRAM_DQ,
	//output		          		DRAM_LDQM,
	//output		          		DRAM_RAS_N,
	//output		          		DRAM_UDQM,
	//output		          		DRAM_WE_N,

	//////////// I2C for Audio and Video-In //////////
	//output		          		FPGA_I2C_SCLK,
	//inout 		          		FPGA_I2C_SDAT,

	//////////// SEG7 //////////
	output		     [6:0]		HEX0,
	output		     [6:0]		HEX1,
	output		     [6:0]		HEX2,
	output		     [6:0]		HEX3,
	//output		     [6:0]		HEX4,
	//output		     [6:0]		HEX5,

	//////////// IR //////////
	//input 		          		IRDA_RXD,
	//output		          		IRDA_TXD,

	//////////// KEY //////////
	input 		     [3:0]		KEY,

	//////////// LED //////////
	output		     [9:0]		LEDR,

	//////////// PS2 //////////
	inout 		          		PS2_CLK,
	//inout 		          		PS2_CLK2,
	inout 		          		PS2_DAT,
	//inout 		          		PS2_DAT2,

	//////////// SW //////////
	input 		     [9:0]		SW,

	//////////// Video-In //////////
	//input 		          		TD_CLK27,
	//input 		     [7:0]		TD_DATA,
	//input 		          		TD_HS,
	//output		          		TD_RESET_N,
	//input 		          		TD_VS,

	//////////// VGA //////////
	output		          		VGA_BLANK_N,
	output		     [7:0]		VGA_B,
	output		          		VGA_CLK,
	output		     [7:0]		VGA_G,
	output		          		VGA_HS,
	output		     [7:0]		VGA_R,
	output		          		VGA_SYNC_N,
	output		          		VGA_VS

	//////////// GPIO_0, GPIO_0 connect to GPIO Default //////////
	//inout 		    [35:0]		GPIO_0,

	//////////// GPIO_1, GPIO_1 connect to GPIO Default //////////
	//inout 		    [35:0]		GPIO_1

);

// Turn off all displays.
assign	HEX0		=	7'h00;
assign	HEX1		=	7'h00;
assign	HEX2		=	7'h00;
assign	HEX3		=	7'h00;

// DONE STANDARD PORT DECLARATION ABOVE
/* HANDLE SIGNALS FOR CIRCUIT */
wire clk;
wire rst;

assign clk = CLOCK_50;
assign rst = SW[0];

wire [9:0]SW_db;

debounce_switches db(
.clk(clk),
.rst(rst),
.SW(SW), 
.SW_db(SW_db)
);

// VGA DRIVER
wire active_pixels; // is on when we're in the active draw space
wire frame_done;
wire [9:0]x; // current x
wire [9:0]y; // current y - 10 bits = 1024 ... a little bit more than we need

/* the 3 signals to set to write to the picture */
reg [14:0] the_vga_draw_frame_write_mem_address;
reg [23:0] the_vga_draw_frame_write_mem_data;
reg the_vga_draw_frame_write_a_pixel;

/* This is the frame driver point that you can write to the draw_frame */
vga_frame_driver my_frame_driver(
	.clk(clk),
	.rst(rst),

	.active_pixels(active_pixels),
	.frame_done(frame_done),

	.x(x),
	.y(y),

	.VGA_BLANK_N(VGA_BLANK_N),
	.VGA_CLK(VGA_CLK),
	.VGA_HS(VGA_HS),
	.VGA_SYNC_N(VGA_SYNC_N),
	.VGA_VS(VGA_VS),
	.VGA_B(VGA_B),
	.VGA_G(VGA_G),
	.VGA_R(VGA_R),

	/* writes to the frame buf - you need to figure out how x and y or other details provide a translation */
	.the_vga_draw_frame_write_mem_address(the_vga_draw_frame_write_mem_address),
	.the_vga_draw_frame_write_mem_data(the_vga_draw_frame_write_mem_data),
	.the_vga_draw_frame_write_a_pixel(the_vga_draw_frame_write_a_pixel)
);
/* idx_location stores all the locations in the */
reg [14:0] idx_location;

reg [15:0] i;
reg [9:0] xcoor;
reg [9:0] ycoor;
reg make_blue_box;
reg make_red_box;
reg blue_stop;
reg red_stop;
//reg make_blue_bullet_box;
//reg blue_bullet_stop;

//blue step enable
reg step_en_in_main_blue;


//red step enable
reg step_en_in_main_red;


// blue bullet step enable
reg bullet_en_in_main_blue;

// red bullet step enable
reg bullet_en_in_main_red;

reg [7:0]S;
reg [7:0]NS;
reg game_reset;




// Blue Box Personalities
wire [9:0] blueX;
wire [9:0] blueY;
wire [9:0] prev_BX;
wire [9:0] prev_BY;
wire [3:0] blue_dir_wire;
wire [3:0] blue_direction;
wire bdraw;
wire b_erase;
Blue_Tank my_Blue_Tank(.rst(rst), .clk(clk), .frame_done(frame_done), .step_en_in_main(step_en_in_main_blue), .game_reset(game_reset), .blue_dir_wire(blue_dir_wire), .redX(redX), .redY(redY), .hit_reset(hit_reset), .blueX(blueX), .blueY(blueY), 
.prev_BX(prev_BX), .prev_BY(prev_BY), .blue_direction(blue_direction), .erase(b_erase));


// Red Box Personalities
wire [9:0] redX;
wire [9:0] redY;
wire [9:0] prev_RX;
wire [9:0] prev_RY;
wire [3:0] red_dir_wire;
wire [3:0] red_direction;
wire rdraw;
wire r_erase;
Red_Tank my_Red_Tank(.rst(rst), .clk(clk), .frame_done(frame_done), .step_en_in_main(step_en_in_main_red), .game_reset(game_reset), .red_dir_wire(red_dir_wire), .blueX(blueX), .blueY(blueY), .hit_reset(hit_reset), .redX(redX), .redY(redY), 
.prev_RX(prev_RX), .prev_RY(prev_RY), .red_direction(red_direction),  .erase(r_erase));



// agnostic regs
reg [9:0] drawX;
reg [9:0] drawY;
reg [2:0] tank_frame_cnt;
reg [2:0] bullet_frame_cnt;
reg [2:0] bullet_step_active;
reg tank_step_active;


//sprite instantiations
wire fdraw;
btankmap bluesprite(drawX, drawY, blue_direction, bdraw);
rtankmap redsprite(drawX, drawY, red_direction, rdraw);
flagmap flagsprite(drawX, drawY, fdraw);

// Blue Bullet Personalities
wire [9:0] bbx;
wire [9:0] bby;
wire [9:0] prev_bbx;
wire [9:0] prev_bby;
wire [3:0] blue_bullet_direction;
wire bb_draw;
wire bb_erase;
wire blue_bullet_wire;
wire bb_hit_red;
wire bb_hit_blue;
bluebullet my_blue_bullet(.clk(clk), .rst(rst), .game_reset(game_reset), .blueX(blueX), .blueY(blueY), .blue_bullet_wire(blue_bullet_wire), 
.bullet_en_in_main_blue(bullet_en_in_main_blue), .blue_direction(blue_direction), .prev_bbx(prev_bbx), .prev_bby(prev_bby), 
.bbx(bbx), .bby(bby), .erase(bb_erase), .blue_bullet_direction(blue_bullet_direction), .redX(redX), .redY(redY), .rbx(rbx), .rby(rby), .rb_draw(rb_draw), .bb_draw(bb_draw), .hit_red(bb_hit_red), .hit_blue(bb_hit_blue));

// Red Bullet Personalities
wire [9:0] rbx;
wire [9:0] rby;
wire [9:0] prev_rbx;
wire [9:0] prev_rby;
wire [3:0] red_bullet_direction;
wire rb_draw;
wire rb_erase;
wire red_bullet_wire;
wire rb_hit_red;
wire rb_hit_blue;
redbullet my_red_bullet(.clk(clk), .rst(rst), .game_reset(game_reset), .redX(redX), .redY(redY), .red_bullet_wire(red_bullet_wire), 
.bullet_en_in_main_red(bullet_en_in_main_red), .red_direction(red_direction), .prev_rbx(prev_rbx), .prev_rby(prev_rby), 
.rbx(rbx), .rby(rby), .erase(rb_erase), .red_bullet_direction(red_bullet_direction), .blueX(blueX), .blueY(blueY), .bbx(bbx), .bby(bby), .bb_draw(bb_draw), .rb_draw(rb_draw), .hit_red(rb_hit_red), .hit_blue(rb_hit_blue));

// Score / Flag state
reg [2:0] blue_score;
reg [2:0] red_score;
reg [2:0] flag_idx;
reg make_flags;
reg [9:0] flag_x;
reg [23:0] flag_color;
reg hit_reset;

always @(posedge clk or negedge rst) begin
	if(rst == 1'b0) begin
		blue_score <= 3'd0;
		red_score  <= 3'd0;
		game_reset <= 1'b0;
		hit_reset <= 1'b0;
	end
	else if(S == INIT) begin
		blue_score <= 3'd0;
		red_score  <= 3'd0;
		game_reset <= 1'b0;
		hit_reset <= 1'b0;
	end
	else begin
		if((bb_hit_red || rb_hit_red) && (blue_score < 3'd4)) begin
			blue_score <= blue_score + 3'd1;
			hit_reset <= 1'b1;
		end
		if((bb_hit_blue || rb_hit_blue) && (red_score < 3'd4)) begin
			red_score <= red_score + 3'd1;
			hit_reset <= 1'b1;
		end
		if(S == SOFT_RST && xcoor == 10'd157 && ycoor == 10'd117)
			hit_reset <= 1'b0;
		if(blue_score > 3'd3 || red_score > 3'd3)
			game_reset <= 1'b1;
	end
end

always @(*) begin
	case(flag_idx)
		3'd0: begin flag_x = 10'd5;   flag_color = (fdraw && (blue_score >= 3'd1)) ? 24'h4A4AF7 : 24'hF7D88F; end
		3'd1: begin flag_x = 10'd12;  flag_color = (fdraw && (blue_score >= 3'd2)) ? 24'h4A4AF7 : 24'hF7D88F; end
		3'd2: begin flag_x = 10'd19;  flag_color = (fdraw && (blue_score >= 3'd3)) ? 24'h4A4AF7 : 24'hF7D88F; end
		3'd3: begin flag_x = 10'd149; flag_color = (fdraw && (red_score  >= 3'd1)) ? 24'hED0909 : 24'hF7D88F; end
		3'd4: begin flag_x = 10'd142; flag_color = (fdraw && (red_score  >= 3'd2)) ? 24'hED0909 : 24'hF7D88F; end
		3'd5: begin flag_x = 10'd135; flag_color = (fdraw && (red_score  >= 3'd3)) ? 24'hED0909 : 24'hF7D88F; end
		default: begin flag_x = 10'd5; flag_color = 24'hF7D88F; end
	endcase
end



// generates tanks! title
wire title_pixel =
	// t
	((ycoor == 10'd1) && (xcoor >= 10'd61) && (xcoor <= 10'd67)) ||
	((xcoor == 10'd64) && (ycoor >= 10'd1) && (ycoor <= 10'd9)) ||
	// a
	((ycoor == 10'd1) && (xcoor >= 10'd71) && (xcoor <= 10'd73)) ||
	(((xcoor == 10'd70) || (xcoor == 10'd74)) && (ycoor >= 10'd2) && (ycoor <= 10'd9)) ||
	((ycoor == 10'd5) && (xcoor >= 10'd70) && (xcoor <= 10'd74)) ||
	// n
	(((xcoor == 10'd77) || (xcoor == 10'd82)) && (ycoor >= 10'd1) && (ycoor <= 10'd9)) ||
	((xcoor == 10'd78) && ((ycoor == 10'd2) || (ycoor == 10'd3))) ||
	((xcoor == 10'd79) && ((ycoor == 10'd4) || (ycoor == 10'd5))) ||
	((xcoor == 10'd80) && ((ycoor == 10'd6) || (ycoor == 10'd7))) ||
	((xcoor == 10'd81) && (ycoor == 10'd8)) ||
	// k
	((xcoor == 10'd85) && (ycoor >= 10'd1) && (ycoor <= 10'd9)) ||
	((xcoor == 10'd86) && ((ycoor == 10'd4) || (ycoor == 10'd5))) ||
	((xcoor == 10'd87) && ((ycoor == 10'd3) || (ycoor == 10'd6))) ||
	((xcoor == 10'd88) && ((ycoor == 10'd2) || (ycoor == 10'd7))) ||
	((xcoor == 10'd89) && ((ycoor == 10'd1) || (ycoor == 10'd8) || (ycoor == 10'd9))) ||
	// s
	(((ycoor == 10'd1) || (ycoor == 10'd5) || (ycoor == 10'd9)) && (xcoor >= 10'd93) && (xcoor <= 10'd95)) ||
	((xcoor == 10'd92) && ((ycoor == 10'd2) || (ycoor == 10'd3) || (ycoor == 10'd4) || (ycoor == 10'd8))) ||
	((xcoor == 10'd96) && ((ycoor == 10'd2) || (ycoor == 10'd6) || (ycoor == 10'd7) || (ycoor == 10'd8))) ||
	// !
	((xcoor == 10'd99) && (((ycoor >= 10'd1) && (ycoor <= 10'd7)) || (ycoor == 10'd9)));

wire barrier_pixel;
wire barrier_outline;
barriers game_barriers(.x(xcoor), .y(ycoor), .box_size(10'd0), .is_barrier(barrier_pixel), .is_outline(barrier_outline));

		
parameter 
	START 			= 8'd0,
	// W2M is write to memory
	W2M_INIT 		= 8'd1,
	W2M_COND 		= 8'd2,
	W2M_INC 			= 8'd3,
	W2M_DONE 		= 8'd4,
	// The RFM = READ_FROM_MEMOERY reading cycles
	RFM_INIT_START = 8'd5,
	RFM_INIT_WAIT 	= 8'd6,
	RFM_DRAWING 	= 8'd7,
	ERROR 			= 8'hFF;

parameter MEMORY_SIZE = 16'd19200; // 160*120 // Number of memory spots ... highly reduced since memory is slow
parameter PIXEL_VIRTUAL_SIZE = 16'd4; // Pixels per spot - therefore 4x4 pixels are drawn per memory location
parameter BOXV	= 10'd07; // vertical max length of box
parameter BOXH = 10'd09; // horizontal max length of box
parameter DIAGV = 10'd08; // vertical length of diagonal sprite
parameter DIAGH = 10'd08; // horizontal width of diagonal sprite
parameter FLAGV = 10'd07; // vertical height of flag sprite
parameter FLAGH = 10'd06; // horizontal width of flag sprite
parameter FLAG_Y = 10'd02; // y-offset of flags in top HUD strip
parameter TANK_FRAME_DIV = 3'd2; // divides tank frames by 4 (15 Hz).
parameter BULLET_FRAME_DIV = 3'd0; // divides bullet frames by 3 (30 Hz).


/* ACTUAL VGA RESOLUTION */
parameter VGA_WIDTH = 16'd640; 
parameter VGA_HEIGHT = 16'd480;

/* Our reduced RESOLUTION 160 by 120 needs a memory of 19,200 words each 24 bits wide */
parameter VIRTUAL_PIXEL_WIDTH = VGA_WIDTH/PIXEL_VIRTUAL_SIZE; // 160
parameter VIRTUAL_PIXEL_HEIGHT = VGA_HEIGHT/PIXEL_VIRTUAL_SIZE; // 120

parameter
	INIT = 8'd8,
	HARD_RST = 8'd18,
	BLUE_KEY_SEL = 8'd9,
	RED_KEY_SEL = 8'd10,
	MOVE = 8'd11,
	BLUE_DRAW = 8'd12,
	RED_DRAW = 8'd13,
	BLUE_CLEANUP = 8'd19,
	RED_CLEANUP = 8'd20,
	BB_DRAW = 8'd27,
	BB_CLEANUP = 8'd28,
	RB_DRAW = 8'd29,
	RB_CLEANUP = 8'd30,
	FLAG_DRAW = 8'd31,
	SOFT_RST = 8'd32,
	WAIT_MOVE = 8'd21,
	WAIT_MOVE_1 = 8'd22,
	WAIT_MOVE_2 = 8'd23,
	WAIT_MOVE_3 = 8'd24,
	WAIT_MOVE_4 = 8'd25,
	PATIENCE = 8'd26;

// Blue Bullet Movements
reg blue_bullet_reg;
reg blue_bullet_pending;
assign blue_bullet_wire = blue_bullet_reg | blue_bullet_pending;

// Red Bullet Movements
reg red_bullet_reg;
reg red_bullet_pending;
assign red_bullet_wire = red_bullet_reg | red_bullet_pending;

	
// Blue Tank Movements
reg [3:0] blue_dir_reg;
reg blue_turn_cw_pending;
reg blue_turn_ccw_pending;
assign blue_dir_wire = {blue_dir_reg[3] | blue_turn_cw_pending, blue_dir_reg[2] | blue_turn_ccw_pending, blue_dir_reg[1:0]};

// Red Tank Movements
reg [3:0] red_dir_reg;
reg red_turn_cw_pending;
reg red_turn_ccw_pending;
assign red_dir_wire = {red_dir_reg[3] | red_turn_cw_pending, red_dir_reg[2] | red_turn_ccw_pending, red_dir_reg[1:0]};


wire [7:0] scan_code;
wire scan_ready;

reg key_handled;
reg ignore_next;


reg [2:0] frame_cnt;

assign LEDR[7:0] = scan_code;
assign LEDR[8]   = ignore_next;
assign LEDR[9]   = scan_ready;

//ps2 instantiation                                                        rst: gemini assumed active-low for SW[0] - may need to change
ps2 my_keyboard(.clock_key(PS2_CLK), .data_key(PS2_DAT), .clock_fpga(clk), .reset(rst), .data_out(scan_code), .new_code(scan_ready));

//ps2 code
always @(posedge clk or negedge rst) begin
	if(rst == 1'b0) begin
		blue_dir_reg <= 4'd0;
		blue_turn_cw_pending <= 1'b0;
		blue_turn_ccw_pending <= 1'b0;
		red_dir_reg <= 4'd0;
		red_turn_cw_pending <= 1'b0;
		red_turn_ccw_pending <= 1'b0;
		blue_bullet_reg <= 1'b0;
		blue_bullet_pending <= 1'b0;
		red_bullet_reg <= 1'b0;
		red_bullet_pending <= 1'b0;
		key_handled <= 1'b0;
		ignore_next <= 1'b0;
	end
	else begin
		if(S == WAIT_MOVE_4 && tank_step_active) begin
			blue_turn_cw_pending <= 1'b0;
			blue_turn_ccw_pending <= 1'b0;
			red_turn_cw_pending <= 1'b0;
			red_turn_ccw_pending <= 1'b0;
		end
		if(S == WAIT_MOVE_4 && bullet_step_active) begin
			blue_bullet_pending <= 1'b0;
			red_bullet_pending <= 1'b0;
		end
		if(scan_ready && (!key_handled)) begin
			key_handled <= 1'b1;
			
			if(scan_code == 8'hF0) begin
				// Key released: flag the next incoming code to be ingonred
				ignore_next <= 1'b1;
			end
			// Code following F0, clear the flag and do nothing
			else if(ignore_next == 1'b1) begin
				ignore_next <= 1'b0;
				case(scan_code)
					8'h1B : blue_dir_reg[0] <= 1'b0; // S released
					8'h1D : blue_dir_reg[1] <= 1'b0; // W released
					8'h1C : blue_dir_reg[2] <= 1'b0; // A released
					8'h23 : blue_dir_reg[3] <= 1'b0; // D released
					8'h42 : red_dir_reg[0]  <= 1'b0; // K released
					8'h43 : red_dir_reg[1]  <= 1'b0; // I released
					8'h3B : red_dir_reg[2]  <= 1'b0; // J released
					8'h4B : red_dir_reg[3]  <= 1'b0; // L released
					8'h24 : blue_bullet_reg <= 1'b0; // E released
					8'h44 : red_bullet_reg  <= 1'b0; // O released
				endcase
			end
			// Valid, fresh key press
			else begin
			
// ------------------ BLUE ENCODINGS ------RED ENCODINGS --------BULLET ENCODINGS--------------
				case(scan_code)
					8'h1B : blue_dir_reg[0] <= 1'b1; // S -> down
					8'h1D : blue_dir_reg[1] <= 1'b1; // W -> up
					8'h1C : begin
						blue_dir_reg[2]       <= 1'b1; // A -> left
						blue_turn_ccw_pending <= 1'b1;
					end
					8'h23 : begin
						blue_dir_reg[3]      <= 1'b1; // D -> right
						blue_turn_cw_pending <= 1'b1;
					end
					8'h42 : red_dir_reg[0]  <= 1'b1; // K -> down
					8'h43 : red_dir_reg[1]  <= 1'b1; // I -> up
					8'h3B : begin
						red_dir_reg[2]       <= 1'b1; // J -> left
						red_turn_ccw_pending <= 1'b1;
					end
					8'h4B : begin
						red_dir_reg[3]      <= 1'b1; // L -> right
						red_turn_cw_pending <= 1'b1;
					end
					8'h24 : begin
						blue_bullet_reg     <= 1'b1; // E -> blue tank fire
						blue_bullet_pending <= 1'b1;
					end
					8'h44 : begin
						red_bullet_reg     <= 1'b1; // O -> red tank fire
						red_bullet_pending <= 1'b1;
					end
				endcase
			end
		end
		else if(!scan_ready) begin
			key_handled <= 1'b0;
		end
		
	end	
end	
	
	
	
// =========================== MAIN FSM =======================================
always @ (posedge clk or negedge rst)
	if(rst == 1'b0)
		S <= HARD_RST;
	else
		S <= NS;

always @ (*)
begin
	case (S)
		INIT: NS = HARD_RST;
		HARD_RST:
		begin
			if(idx_location == 15'd19199)
				NS = PATIENCE;
			else
				NS = HARD_RST;
		end
		BLUE_DRAW: begin 
				if(make_blue_box == 1'b1)
					NS = BLUE_CLEANUP;
				else
					NS = BLUE_DRAW;
				end
		BLUE_CLEANUP: begin 
					if(blue_stop == 1'b1)
						NS = RED_DRAW;
					else
						NS = BLUE_CLEANUP;
					end
					
		RED_DRAW: begin
					if(make_red_box == 1'b1)
					NS = RED_CLEANUP;
				else
					NS = RED_DRAW;
				end
				
		RED_CLEANUP: begin 
					if(red_stop == 1'b1)
						NS = BB_DRAW;
					else
						NS = RED_CLEANUP;
					end
		BB_DRAW: NS = RB_DRAW; 
		RB_DRAW: NS = FLAG_DRAW;
		FLAG_DRAW: begin
					if(make_flags == 1'b1)
						NS = PATIENCE;
					else
						NS = FLAG_DRAW;
					end
		BB_CLEANUP: NS = RB_CLEANUP;
		RB_CLEANUP: NS = BLUE_DRAW;
		SOFT_RST: begin
			if(xcoor == 10'd157 && ycoor == 10'd117)
				NS = PATIENCE;
			else
				NS = SOFT_RST;
		end
		WAIT_MOVE: begin
			if (frame_done == 1'b1) begin
				if (tank_frame_cnt == TANK_FRAME_DIV || bullet_frame_cnt == BULLET_FRAME_DIV) // move every 3 frames (adjust higher to slow down)
					NS = WAIT_MOVE_1;
				else
					NS = PATIENCE;
			end
			else
				NS = WAIT_MOVE;
		end
		WAIT_MOVE_1: NS = WAIT_MOVE_2;
		WAIT_MOVE_2: NS = WAIT_MOVE_3;
		WAIT_MOVE_3: NS = WAIT_MOVE_4;
		WAIT_MOVE_4: NS = BB_CLEANUP;
		PATIENCE: 
		begin
			if(frame_done == 1'b0)
				NS = WAIT_MOVE;
			else if(frame_done == 1'b1 && game_reset == 1'b1) // resets the game when the score reaches 4.
				NS = INIT;
			else if(frame_done == 1'b1 && hit_reset == 1'b1)
				NS = SOFT_RST;
			else
				NS = PATIENCE;
		end
		default: NS = INIT;
	endcase
end

always @ (posedge clk or negedge rst)
begin
	if(rst == 1'b0)
	begin
		idx_location <= 15'd0;
		xcoor <= 10'd0;
		ycoor <= 10'd0;
		drawX <= 10'd0;
		blue_stop <= 1'b0;
		red_stop <= 1'b0;
		drawY <= 10'd0;
		make_blue_box <= 1'b0;
		make_red_box <= 1'b0;
		make_flags <= 1'b0;
		flag_idx <= 3'd0;
		step_en_in_main_blue <= 1'b0;
		step_en_in_main_red <= 1'b0;
		bullet_en_in_main_blue <= 1'b0;
		bullet_en_in_main_red <= 1'b0;
		tank_frame_cnt <= 3'd0;
		bullet_frame_cnt <= 3'd0;
		tank_step_active <= 1'b0;
		the_vga_draw_frame_write_mem_address <= 15'd0;
		the_vga_draw_frame_write_mem_data <= 24'd0;
		the_vga_draw_frame_write_a_pixel <= 1'b0;
	end
	else
	begin
		case (S)
			INIT:
			begin			
				idx_location <= 15'd0;
				xcoor <= 10'd0;
				ycoor <= 10'd0;
				make_blue_box <= 1'b0;
				blue_stop <= 1'b0;
				drawX <= 10'd0;
				drawY <= 10'd0;
				make_red_box <= 1'b0;
				red_stop <= 1'b0;
				make_flags <= 1'b0;
				flag_idx <= 3'd0;
				step_en_in_main_blue <= 1'b0;
				step_en_in_main_red <= 1'b0;
				bullet_en_in_main_blue <= 1'b0;
				bullet_en_in_main_red <= 1'b0;
				tank_frame_cnt <= 3'd0;
				bullet_frame_cnt <= 3'd0;
				tank_step_active <= 1'b0;
				the_vga_draw_frame_write_mem_address <= 15'd0;
				the_vga_draw_frame_write_mem_data <= 24'd0;
				the_vga_draw_frame_write_a_pixel <= 1'b0;
			end
			SOFT_RST:
			begin
				the_vga_draw_frame_write_a_pixel <= 1'b1;
				idx_location <= ((15'd120 * xcoor) + ycoor);
				the_vga_draw_frame_write_mem_address <= ((15'd120 * xcoor) + ycoor);
				if(barrier_outline)
					the_vga_draw_frame_write_mem_data <= 24'h181425;
				else if(barrier_pixel)
					the_vga_draw_frame_write_mem_data <= 24'hD77643;
				else
					the_vga_draw_frame_write_mem_data <= 24'hF7D88F;
					
				//increment strictly inside orange border (x: 2..157, y: 13..117)
				if(xcoor != 10'd157 && ycoor == 10'd117)
				begin
					xcoor <= xcoor + 1'b1;
					ycoor <= 10'd13;
				end
				else if(xcoor == 10'd157 && ycoor == 10'd117) begin
					xcoor <= xcoor;
					ycoor <= ycoor;
				end
				else	
					ycoor <= ycoor + 1'b1;
			end
			HARD_RST:
			begin
				the_vga_draw_frame_write_a_pixel <= 1'b1;
				idx_location <= ((15'd120 * xcoor) + ycoor);
				the_vga_draw_frame_write_mem_address <= ((15'd120 * xcoor) + ycoor);
				
				//orange border and title generation
				if((xcoor < VIRTUAL_PIXEL_WIDTH) & ((ycoor >= 10'd11 & ycoor < 10'd13) | ycoor > 10'd117))
					the_vga_draw_frame_write_mem_data <= 24'hFF781F;
				else if((xcoor < 10'd2 | xcoor > 10'd157) & (ycoor >= 10'd11 & ycoor < VIRTUAL_PIXEL_HEIGHT))
					the_vga_draw_frame_write_mem_data <= 24'hFF781F;
				else if(title_pixel)
					the_vga_draw_frame_write_mem_data <= 24'h000000;
				else if(barrier_outline)
					the_vga_draw_frame_write_mem_data <= 24'h181425;
				else if(barrier_pixel)
					the_vga_draw_frame_write_mem_data <= 24'hD77643;
				else
					the_vga_draw_frame_write_mem_data <= 24'hF7D88F;
				
				//increment
				if(xcoor != 10'd159 & ycoor == 10'd119)
				begin
					xcoor <= xcoor + 1'b1;
					ycoor <= 10'd0;
				end
				else if(xcoor == 10'd159 && ycoor == 10'd119) begin
					xcoor <= xcoor;
					ycoor <= ycoor;
				end
				else	
					ycoor <= ycoor + 1'b1;
			end
			
// --------------------------- BLUE DRAW --------------------------
			BLUE_DRAW: begin
				step_en_in_main_red <= 1'b0;
				step_en_in_main_blue <= 1'b0;
				the_vga_draw_frame_write_a_pixel <= 1'b1;
					if(make_blue_box == 1'b0) begin
						the_vga_draw_frame_write_mem_address <= (15'd120 * (blueX + drawX)) + (blueY + drawY);
						if(bdraw == 1'b1)
							the_vga_draw_frame_write_mem_data <= 24'h4A4AF7; // pick the blue
						else
							the_vga_draw_frame_write_mem_data <= 24'hF7D88F;
						
						//Incrementing
						if(blue_direction == 4'd0 || blue_direction == 4'd4) begin
							if(drawX < (BOXH - 1'b1))
								drawX <= drawX + 1'b1;
							else begin
								drawX <= 10'd0;
								if(drawY < (BOXV - 1'b1))
									drawY <= drawY + 1'b1;
								else begin
									make_blue_box <= 1'b1;
									drawX <= 10'b0;
									drawY <= 10'b0;
								end
							end
						end
						else if(blue_direction == 4'd2 || blue_direction == 4'd6) begin
							if(drawX < (BOXV - 1'b1))
								drawX <= drawX + 1'b1;
							else begin
								drawX <= 10'd0;
								if(drawY < (BOXH - 1'b1))
									drawY <= drawY + 1'b1;
								else begin
									make_blue_box <= 1'b1;
									drawX <= 10'b0;
									drawY <= 10'b0;
								end
							end
						end
						else begin
							if(drawX < (DIAGH - 1'b1))
								drawX <= drawX + 1'b1;
							else begin
								drawX <= 10'd0;
								if(drawY < (DIAGV - 1'b1))
									drawY <= drawY + 1'b1;
								else begin
									make_blue_box <= 1'b1;
									drawX <= 10'b0;
									drawY <= 10'b0;
								end
							end
						end
					end
				end
				// --------------------- RED DRAW -----------------------------------------				
				
			RED_DRAW: begin
				the_vga_draw_frame_write_a_pixel <= 1'b1;
				if(make_red_box == 1'b0) begin
					// RED BOX DRAW
						the_vga_draw_frame_write_mem_address <= (15'd120 * (redX + drawX)) + (redY + drawY);
						if(rdraw == 1'b1)
							the_vga_draw_frame_write_mem_data <= 24'hED0909; // pick the red
						else
							the_vga_draw_frame_write_mem_data <= 24'hF7D88F;
						
						// Incrementing
						if(red_direction == 4'd0 || red_direction == 4'd4) begin
							if(drawX < (BOXH - 1'b1))
								drawX <= drawX + 1'b1;
							else begin
								drawX <= 10'd0;
								if(drawY < (BOXV - 1'b1))
									drawY <= drawY + 1'b1;
								else begin
									make_red_box <= 1'b1;
									drawX <= 10'b0;
									drawY <= 10'b0;
								end
							end
						end
						else if(red_direction == 4'd2 || red_direction == 4'd6) begin
							if(drawX < (BOXV - 1'b1))
								drawX <= drawX + 1'b1;
							else begin
								drawX <= 10'd0;
								if(drawY < (BOXH - 1'b1))
									drawY <= drawY + 1'b1;
								else begin
									make_red_box <= 1'b1;
									drawX <= 10'b0;
									drawY <= 10'b0;
								end
							end
						end
						else begin
							if(drawX < (DIAGH - 1'b1))
								drawX <= drawX + 1'b1;
							else begin
								drawX <= 10'd0;
								if(drawY < (DIAGV - 1'b1))
									drawY <= drawY + 1'b1;
								else begin
									make_red_box <= 1'b1;
									drawX <= 10'b0;
									drawY <= 10'b0;
								end
							end
						end
					end
			end
// -------------------- BLUE CLEANUP -------------------------------------
			BLUE_CLEANUP:
				begin
					if(blue_stop == 1'b0) begin
						make_blue_box <= 1'b0;
						the_vga_draw_frame_write_mem_data <= 24'hF7D88F;
						if(prev_BX == blueX && prev_BY == blueY) begin
							the_vga_draw_frame_write_a_pixel <= 1'b1;
							if(blue_direction == 4'd2 || blue_direction == 4'd6) begin
								the_vga_draw_frame_write_mem_address <= (15'd120 * (blueX + BOXV + drawX)) + (blueY + drawY);
								if(drawX < (BOXH - BOXV - 1'b1))
									drawX <= drawX + 1'b1;
								else begin
									drawX <= 10'd0;
									if(drawY < (BOXH - 1'b1))
										drawY <= drawY + 1'b1;
									else begin
										blue_stop <= 1'b1;
										drawX <= 10'b0;
										drawY <= 10'b0;
									end
								end
							end
							else if(blue_direction == 4'd0 || blue_direction == 4'd4) begin
								the_vga_draw_frame_write_mem_address <= (15'd120 * (blueX + drawX)) + (blueY + BOXV + drawY);
								if(drawX < (BOXH - 1'b1))
									drawX <= drawX + 1'b1;
								else begin
									drawX <= 10'd0;
									if(drawY < (BOXH - BOXV - 1'b1))
										drawY <= drawY + 1'b1;
									else begin
										blue_stop <= 1'b1;
										drawX <= 10'b0;
										drawY <= 10'b0;
									end
								end
							end
							else begin
								if(drawX == 10'd0) begin
									the_vga_draw_frame_write_mem_address <= (15'd120 * (blueX + DIAGH)) + (blueY + drawY);
									if(drawY < (DIAGV - 1'b1))
										drawY <= drawY + 1'b1;
									else begin
										drawX <= 10'd1;
										drawY <= 10'd0;
									end
								end
								else begin
									the_vga_draw_frame_write_mem_address <= (15'd120 * (blueX + drawX - 1'b1)) + (blueY + DIAGV);
									if(drawX < BOXH)
										drawX <= drawX + 1'b1;
									else begin
										blue_stop <= 1'b1;
										drawX <= 10'b0;
										drawY <= 10'b0;
									end
								end
							end
						end
						else case (blue_direction)
							4'd2: //down
							begin
								the_vga_draw_frame_write_a_pixel <= 1'b1;
								if(drawY == 10'd0) begin
									the_vga_draw_frame_write_mem_address <= (15'd120 * (prev_BX + drawX)) + prev_BY;
									if(drawX < (BOXH - 1'b1))
										drawX <= drawX + 1'b1;
									else begin
										drawX <= BOXV;
										drawY <= 10'd1;
									end
								end
								else begin
									the_vga_draw_frame_write_mem_address <= (15'd120 * (blueX + drawX)) + (blueY + drawY - 1'b1);
									if(drawX < (BOXH - 1'b1))
										drawX <= drawX + 1'b1;
									else begin
										drawX <= BOXV;
										if(drawY < BOXV)
											drawY <= drawY + 1'b1;
										else begin
											blue_stop <= 1'b1;
											drawX <= 10'b0;
											drawY <= 10'b0;
										end
									end
								end
							end
							4'd6: //up
							begin
								the_vga_draw_frame_write_a_pixel <= 1'b1;
								if(drawY == 10'd0) begin
									the_vga_draw_frame_write_mem_address <= (15'd120 * (prev_BX + drawX)) + (prev_BY + BOXH - 1'b1);
									if(drawX < (BOXV - 1'b1))
										drawX <= drawX + 1'b1;
									else begin
										drawX <= BOXV;
										drawY <= 10'd1;
									end
								end
								else begin
									the_vga_draw_frame_write_mem_address <= (15'd120 * (blueX + drawX)) + (blueY + drawY - 1'b1);
									if(drawX < (BOXH - 1'b1))
										drawX <= drawX + 1'b1;
									else begin
										drawX <= BOXV;
										if(drawY < BOXH)
											drawY <= drawY + 1'b1;
										else begin
											blue_stop <= 1'b1;
											drawX <= 10'b0;
											drawY <= 10'b0;
										end
									end
								end
							end
							4'd4: //left
							begin
								the_vga_draw_frame_write_a_pixel <= 1'b1;
								if(drawX == 10'd0) begin
									the_vga_draw_frame_write_mem_address <= (15'd120 * (prev_BX + BOXH - 1'b1)) + (prev_BY + drawY);
									if(drawY < (BOXV - 1'b1))
										drawY <= drawY + 1'b1;
									else begin
										drawX <= 10'd1;
										drawY <= BOXV;
									end
								end
								else begin
									the_vga_draw_frame_write_mem_address <= (15'd120 * (blueX + drawX - 1'b1)) + (blueY + drawY);
									if(drawY < (BOXH - 1'b1))
										drawY <= drawY + 1'b1;
									else begin
										drawY <= BOXV;
										if(drawX < BOXH)
											drawX <= drawX + 1'b1;
										else begin
											blue_stop <= 1'b1;
											drawX <= 10'b0;
											drawY <= 10'b0;
										end
									end
								end
							end
							4'd0: //right
							begin
								the_vga_draw_frame_write_a_pixel <= 1'b1;
								if(drawX == 10'd0) begin
									the_vga_draw_frame_write_mem_address <= (15'd120 * prev_BX) + (prev_BY + drawY);
									if(drawY < (BOXH - 1'b1))
										drawY <= drawY + 1'b1;
									else begin
										drawX <= 10'd1;
										drawY <= BOXV;
									end
								end
								else begin
									the_vga_draw_frame_write_mem_address <= (15'd120 * (blueX + drawX - 1'b1)) + (blueY + drawY);
									if(drawY < (BOXH - 1'b1))
										drawY <= drawY + 1'b1;
									else begin
										drawY <= BOXV;
										if(drawX < BOXV)
											drawX <= drawX + 1'b1;
										else begin
											blue_stop <= 1'b1;
											drawX <= 10'b0;
											drawY <= 10'b0;
										end
									end
								end
							end
							4'd7: //northeast
							begin
								the_vga_draw_frame_write_a_pixel <= 1'b1;
								if(drawX == 10'd0) begin
									the_vga_draw_frame_write_mem_address <= (15'd120 * prev_BX) + (prev_BY + drawY);
									if(drawY < (BOXH - 1'b1))
										drawY <= drawY + 1'b1;
									else begin
										drawX <= 10'd1;
										drawY <= DIAGV - 1'b1;
									end
								end
								else begin
									the_vga_draw_frame_write_mem_address <= (15'd120 * (prev_BX + drawX)) + (prev_BY + drawY);
									if(drawX < (BOXH - 1'b1))
										drawX <= drawX + 1'b1;
									else begin
										drawX <= 10'd1;
										if(drawY < (BOXH - 1'b1))
											drawY <= drawY + 1'b1;
										else begin
											blue_stop <= 1'b1;
											drawX <= 10'b0;
											drawY <= 10'b0;
										end
									end
								end
							end
							4'd1: //southeast
							begin
								the_vga_draw_frame_write_a_pixel <= 1'b1;
								if(drawX == 10'd0) begin
									the_vga_draw_frame_write_mem_address <= (15'd120 * prev_BX) + (prev_BY + drawY);
									if(drawY < (BOXH - 1'b1))
										drawY <= drawY + 1'b1;
									else begin
										drawX <= 10'd1;
										drawY <= 10'd0;
									end
								end
								else begin
									the_vga_draw_frame_write_mem_address <= (15'd120 * (prev_BX + drawX)) + prev_BY;
									if(drawX < (BOXH - 1'b1))
										drawX <= drawX + 1'b1;
									else begin
										blue_stop <= 1'b1;
										drawX <= 10'b0;
										drawY <= 10'b0;
									end
								end
							end
							4'd3: //southwest
							begin
								the_vga_draw_frame_write_a_pixel <= 1'b1;
								if(drawY == 10'd0) begin
									the_vga_draw_frame_write_mem_address <= (15'd120 * (prev_BX + drawX)) + prev_BY;
									if(drawX < (BOXH - 1'b1))
										drawX <= drawX + 1'b1;
									else begin
										drawX <= DIAGH - 1'b1;
										drawY <= 10'd1;
									end
								end
								else begin
									the_vga_draw_frame_write_mem_address <= (15'd120 * (prev_BX + drawX)) + (prev_BY + drawY);
									if(drawX < (BOXH - 1'b1))
										drawX <= drawX + 1'b1;
									else begin
										drawX <= DIAGH - 1'b1;
										if(drawY < (BOXH - 1'b1))
											drawY <= drawY + 1'b1;
										else begin
											blue_stop <= 1'b1;
											drawX <= 10'b0;
											drawY <= 10'b0;
										end
									end
								end
							end
							4'd5: //northwest
							begin
								the_vga_draw_frame_write_a_pixel <= 1'b1;
								if(drawY < (DIAGV - 1'b1)) begin
									the_vga_draw_frame_write_mem_address <= (15'd120 * (prev_BX + DIAGH - 1'b1 + drawX)) + (prev_BY + drawY);
									if(drawX < (BOXH - DIAGH))
										drawX <= drawX + 1'b1;
									else begin
										drawX <= 10'd0;
										drawY <= drawY + 1'b1;
									end
								end
								else begin
									the_vga_draw_frame_write_mem_address <= (15'd120 * (prev_BX + drawX)) + (prev_BY + drawY);
									if(drawX < (BOXH - 1'b1))
										drawX <= drawX + 1'b1;
									else begin
										drawX <= 10'd0;
										if(drawY < (BOXH - 1'b1))
											drawY <= drawY + 1'b1;
										else begin
											blue_stop <= 1'b1;
											drawX <= 10'b0;
											drawY <= 10'b0;
										end
									end
								end
							end
						endcase
					end
				end
				
// ------------------- RED CLEANUP ------------------------------------
				RED_CLEANUP:
				begin	
					if(red_stop == 1'b0) begin
						make_red_box <= 1'b0;
						the_vga_draw_frame_write_mem_data <= 24'hF7D88F;
						if(prev_RX == redX && prev_RY == redY) begin
							the_vga_draw_frame_write_a_pixel <= 1'b1;
							if(red_direction == 4'd2 || red_direction == 4'd6) begin
								the_vga_draw_frame_write_mem_address <= (15'd120 * (redX + BOXV + drawX)) + (redY + drawY);
								if(drawX < (BOXH - BOXV - 1'b1))
									drawX <= drawX + 1'b1;
								else begin
									drawX <= 10'd0;
									if(drawY < (BOXH - 1'b1))
										drawY <= drawY + 1'b1;
									else begin
										red_stop <= 1'b1;
										drawX <= 10'b0;
										drawY <= 10'b0;
									end
								end
							end
							else if(red_direction == 4'd0 || red_direction == 4'd4) begin
								the_vga_draw_frame_write_mem_address <= (15'd120 * (redX + drawX)) + (redY + BOXV + drawY);
								if(drawX < (BOXH - 1'b1))
									drawX <= drawX + 1'b1;
								else begin
									drawX <= 10'd0;
									if(drawY < (BOXH - BOXV - 1'b1))
										drawY <= drawY + 1'b1;
									else begin
										red_stop <= 1'b1;
										drawX <= 10'b0;
										drawY <= 10'b0;
									end
								end
							end
							else begin
								if(drawX == 10'd0) begin
									the_vga_draw_frame_write_mem_address <= (15'd120 * (redX + DIAGH)) + (redY + drawY);
									if(drawY < (DIAGV - 1'b1))
										drawY <= drawY + 1'b1;
									else begin
										drawX <= 10'd1;
										drawY <= 10'd0;
									end
								end
								else begin
									the_vga_draw_frame_write_mem_address <= (15'd120 * (redX + drawX - 1'b1)) + (redY + DIAGV);
									if(drawX < BOXH)
										drawX <= drawX + 1'b1;
									else begin
										red_stop <= 1'b1;
										drawX <= 10'b0;
										drawY <= 10'b0;
									end
								end
							end
						end
						else case (red_direction)
							4'd2: //down
							begin
								the_vga_draw_frame_write_a_pixel <= 1'b1;
								if(drawY == 10'd0) begin
									the_vga_draw_frame_write_mem_address <= (15'd120 * (prev_RX + drawX)) + prev_RY;
									if(drawX < (BOXH - 1'b1))
										drawX <= drawX + 1'b1;
									else begin
										drawX <= BOXV;
										drawY <= 10'd1;
									end
								end
								else begin
									the_vga_draw_frame_write_mem_address <= (15'd120 * (redX + drawX)) + (redY + drawY - 1'b1);
									if(drawX < (BOXH - 1'b1))
										drawX <= drawX + 1'b1;
									else begin
										drawX <= BOXV;
										if(drawY < BOXV)
											drawY <= drawY + 1'b1;
										else begin
											red_stop <= 1'b1;
											drawX <= 10'b0;
											drawY <= 10'b0;
										end
									end
								end
							end
							4'd6: //up
							begin
								the_vga_draw_frame_write_a_pixel <= 1'b1;
								if(drawY == 10'd0) begin
									the_vga_draw_frame_write_mem_address <= (15'd120 * (prev_RX + drawX)) + (prev_RY + BOXH - 1'b1);
									if(drawX < (BOXV - 1'b1))
										drawX <= drawX + 1'b1;
									else begin
										drawX <= BOXV;
										drawY <= 10'd1;
									end
								end
								else begin
									the_vga_draw_frame_write_mem_address <= (15'd120 * (redX + drawX)) + (redY + drawY - 1'b1);
									if(drawX < (BOXH - 1'b1))
										drawX <= drawX + 1'b1;
									else begin
										drawX <= BOXV;
										if(drawY < BOXH)
											drawY <= drawY + 1'b1;
										else begin
											red_stop <= 1'b1;
											drawX <= 10'b0;
											drawY <= 10'b0;
										end
									end
								end
							end
							4'd4: //left
							begin
								the_vga_draw_frame_write_a_pixel <= 1'b1;
								if(drawX == 10'd0) begin
									the_vga_draw_frame_write_mem_address <= (15'd120 * (prev_RX + BOXH - 1'b1)) + (prev_RY + drawY);
									if(drawY < (BOXV - 1'b1))
										drawY <= drawY + 1'b1;
									else begin
										drawX <= 10'd1;
										drawY <= BOXV;
									end
								end
								else begin
									the_vga_draw_frame_write_mem_address <= (15'd120 * (redX + drawX - 1'b1)) + (redY + drawY);
									if(drawY < (BOXH - 1'b1))
										drawY <= drawY + 1'b1;
									else begin
										drawY <= BOXV;
										if(drawX < BOXH)
											drawX <= drawX + 1'b1;
										else begin
											red_stop <= 1'b1;
											drawX <= 10'b0;
											drawY <= 10'b0;
										end
									end
								end
							end
							4'd0: //right
							begin
								the_vga_draw_frame_write_a_pixel <= 1'b1;
								if(drawX == 10'd0) begin
									the_vga_draw_frame_write_mem_address <= (15'd120 * prev_RX) + (prev_RY + drawY);
									if(drawY < (BOXH - 1'b1))
										drawY <= drawY + 1'b1;
									else begin
										drawX <= 10'd1;
										drawY <= BOXV;
									end
								end
								else begin
									the_vga_draw_frame_write_mem_address <= (15'd120 * (redX + drawX - 1'b1)) + (redY + drawY);
									if(drawY < (BOXH - 1'b1))
										drawY <= drawY + 1'b1;
									else begin
										drawY <= BOXV;
										if(drawX < BOXV)
											drawX <= drawX + 1'b1;
										else begin
											red_stop <= 1'b1;
											drawX <= 10'b0;
											drawY <= 10'b0;
										end
									end
								end
							end
							4'd7: //northeast
							begin
								the_vga_draw_frame_write_a_pixel <= 1'b1;
								if(drawX == 10'd0) begin
									the_vga_draw_frame_write_mem_address <= (15'd120 * prev_RX) + (prev_RY + drawY);
									if(drawY < (BOXH - 1'b1))
										drawY <= drawY + 1'b1;
									else begin
										drawX <= 10'd1;
										drawY <= DIAGV - 1'b1;
									end
								end
								else begin
									the_vga_draw_frame_write_mem_address <= (15'd120 * (prev_RX + drawX)) + (prev_RY + drawY);
									if(drawX < (BOXH - 1'b1))
										drawX <= drawX + 1'b1;
									else begin
										drawX <= 10'd1;
										if(drawY < (BOXH - 1'b1))
											drawY <= drawY + 1'b1;
										else begin
											red_stop <= 1'b1;
											drawX <= 10'b0;
											drawY <= 10'b0;
										end
									end
								end
							end
							4'd1: //southeast
							begin
								the_vga_draw_frame_write_a_pixel <= 1'b1;
								if(drawX == 10'd0) begin
									the_vga_draw_frame_write_mem_address <= (15'd120 * prev_RX) + (prev_RY + drawY);
									if(drawY < (BOXH - 1'b1))
										drawY <= drawY + 1'b1;
									else begin
										drawX <= 10'd1;
										drawY <= 10'd0;
									end
								end
								else begin
									the_vga_draw_frame_write_mem_address <= (15'd120 * (prev_RX + drawX)) + prev_RY;
									if(drawX < (BOXH - 1'b1))
										drawX <= drawX + 1'b1;
									else begin
										red_stop <= 1'b1;
										drawX <= 10'b0;
										drawY <= 10'b0;
									end
								end
							end
							4'd3: //southwest
							begin
								the_vga_draw_frame_write_a_pixel <= 1'b1;
								if(drawY == 10'd0) begin
									the_vga_draw_frame_write_mem_address <= (15'd120 * (prev_RX + drawX)) + prev_RY;
									if(drawX < (BOXH - 1'b1))
										drawX <= drawX + 1'b1;
									else begin
										drawX <= DIAGH - 1'b1;
										drawY <= 10'd1;
									end
								end
								else begin
									the_vga_draw_frame_write_mem_address <= (15'd120 * (prev_RX + drawX)) + (prev_RY + drawY);
									if(drawX < (BOXH - 1'b1))
										drawX <= drawX + 1'b1;
									else begin
										drawX <= DIAGH - 1'b1;
										if(drawY < (BOXH - 1'b1))
											drawY <= drawY + 1'b1;
										else begin
											red_stop <= 1'b1;
											drawX <= 10'b0;
											drawY <= 10'b0;
										end
									end
								end
							end
							4'd5: //northwest
							begin
								the_vga_draw_frame_write_a_pixel <= 1'b1;
								if(drawY < (DIAGV - 1'b1)) begin
									the_vga_draw_frame_write_mem_address <= (15'd120 * (prev_RX + DIAGH - 1'b1 + drawX)) + (prev_RY + drawY);
									if(drawX < (BOXH - DIAGH))
										drawX <= drawX + 1'b1;
									else begin
										drawX <= 10'd0;
										drawY <= drawY + 1'b1;
									end
								end
								else begin
									the_vga_draw_frame_write_mem_address <= (15'd120 * (prev_RX + drawX)) + (prev_RY + drawY);
									if(drawX < (BOXH - 1'b1))
										drawX <= drawX + 1'b1;
									else begin
										drawX <= 10'd0;
										if(drawY < (BOXH - 1'b1))
											drawY <= drawY + 1'b1;
										else begin
											red_stop <= 1'b1;
											drawX <= 10'b0;
											drawY <= 10'b0;
										end
									end
								end
							end
						endcase
					end
				end
				
// ----------------- BLUE BULLET DRAW ----------------------
				BB_DRAW:
				begin
					bullet_en_in_main_blue <= 1'b0;
					//step_en_in_main_red <= 1'b0;
					if(bb_draw == 1'b1)
					begin
						the_vga_draw_frame_write_a_pixel <= 1'b1;
						the_vga_draw_frame_write_mem_address <= (15'd120 * (bbx)) + (bby);
						the_vga_draw_frame_write_mem_data <= 24'h4A4AF7; // draw blue
					end
					else
						the_vga_draw_frame_write_a_pixel <= 1'b0; // draw desert
							
					//Incrementing
					
						
							/*if(drawX < (BOXH - 1'b1))
								drawX <= drawX + 1'b1;
							else begin
								drawX <= 10'd0;
								if(drawY < (BOXV - 1'b1))
									drawY <= drawY + 1'b1;
								else begin
									make_blue_box <= 1'b1;
									drawX <= 10'b0;
									drawY <= 10'b0;
								end
							end*/
				end
				
// ------------------- BLUE BULLET CLEANUP -------------------------	
				BB_CLEANUP:
				begin
					bullet_en_in_main_blue <= 1'b0;
					//bullet_en_in_main_blue <= 1'b1;
					if(prev_bbx >= 10'd2 && prev_bby >= 10'd13) begin
						the_vga_draw_frame_write_a_pixel <= 1'b1;
						the_vga_draw_frame_write_mem_data <= 24'hF7D88F;
						the_vga_draw_frame_write_mem_address <= (15'd120 * (prev_bbx)) + (prev_bby);
					end
					else
						the_vga_draw_frame_write_a_pixel <= 1'b0;

					
					/*case (blue_bullet_direction)
						4'd0:
						begin
							the_vga_draw_frame_write_mem_address <= (15'd120 * (prev_bbx)) + (prev_bby);
						end
						4'd1:
						begin
							the_vga_draw_frame_write_mem_address <= (15'd120 * (prev_bbx)) + (prev_bby);
						end
						4'd2:
						begin
							the_vga_draw_frame_write_mem_address <= (15'd120 * (prev_bbx)) + (prev_bby);
						end
						4'd3:
						begin
							the_vga_draw_frame_write_mem_address <= (15'd120 * (prev_bbx)) + (prev_bby);
						end
						default: the_vga_draw_frame_write_mem_address <= (15'd120 * (bbx)) + (bby);
					endcase*/
				end

// ----------------- RED BULLET DRAW ----------------------
				RB_DRAW:
				begin
					bullet_en_in_main_red <= 1'b0;
					if(rb_draw == 1'b1)
					begin
						the_vga_draw_frame_write_a_pixel <= 1'b1;
						the_vga_draw_frame_write_mem_address <= (15'd120 * (rbx)) + (rby);
						the_vga_draw_frame_write_mem_data <= 24'hED0909; // draw red
					end
					else
						the_vga_draw_frame_write_a_pixel <= 1'b0; // draw desert
				end

// ------------------- RED BULLET CLEANUP -------------------------
				RB_CLEANUP:
				begin
					if(prev_rbx >= 10'd2 && prev_rby >= 10'd13) begin
						the_vga_draw_frame_write_a_pixel <= 1'b1;
						the_vga_draw_frame_write_mem_data <= 24'hF7D88F;
						the_vga_draw_frame_write_mem_address <= (15'd120 * (prev_rbx)) + (prev_rby);
					end
					else
						the_vga_draw_frame_write_a_pixel <= 1'b0;
				end

// ------------------- FLAG DRAW -------------------------
				FLAG_DRAW:
				begin
					if(make_flags == 1'b0) begin
						the_vga_draw_frame_write_a_pixel <= 1'b1;
						the_vga_draw_frame_write_mem_address <= (15'd120 * (flag_x + drawX)) + (FLAG_Y + drawY);
						the_vga_draw_frame_write_mem_data <= flag_color;

						if(drawX < (FLAGH - 1'b1))
							drawX <= drawX + 1'b1;
						else begin
							drawX <= 10'd0;
							if(drawY < (FLAGV - 1'b1))
								drawY <= drawY + 1'b1;
							else begin
								drawY <= 10'd0;
								if(flag_idx < 3'd5)
									flag_idx <= flag_idx + 3'd1;
								else begin
									make_flags <= 1'b1;
									
									flag_idx <= 3'd0;
								end
							end
						end
					end
					else
						the_vga_draw_frame_write_a_pixel <= 1'b0;
				end
				
				
				
					/*if(blue_stop == 1'b0) begin
						//make_blue_box <= 1'b0;
						the_vga_draw_frame_write_mem_data <= 24'hF7D88F;
						case (blue_direction)
							4'd0: //down
							begin
								
								the_vga_draw_frame_write_mem_address <= (15'd120 * (prev_bbx + drawX)) + prev_bby;
								the_vga_draw_frame_write_a_pixel <= 1'b1;
								
								
								
								if(drawX < (BOXH - 1'b1))
									drawX <= drawX + 1'b1;
								else begin
									blue_stop <= 1'b1;
									drawX <= 10'b0;
									drawY <= 10'b0;
								end
							end
							4'd1: //up
							begin
								the_vga_draw_frame_write_mem_address <= (15'd120 * (prev_BX + drawX)) + (prev_BY + BOXV - 1'b1);
								the_vga_draw_frame_write_a_pixel <= 1'b1;
								if(drawX < (BOXH - 1'b1))
									drawX <= drawX + 1'b1;
								else begin
									blue_stop <= 1'b1;
									drawX <= 10'b0;
									drawY <= 10'b0;
								end
							end
							4'd2: //left
							begin
								the_vga_draw_frame_write_mem_address <= (15'd120 * (prev_BX + BOXH - 1'b1)) + (prev_BY + drawY);
								the_vga_draw_frame_write_a_pixel <= 1'b1;
								if(drawY < (BOXV - 1'b1))
									drawY <= drawY + 1'b1;
								else begin
									blue_stop <= 1'b1;
									drawX <= 10'b0;
									drawY <= 10'b0;
								end
							end
							4'd3: //right
							begin
								the_vga_draw_frame_write_mem_address <= (15'd120 * prev_BX) + (prev_BY + drawY);
								the_vga_draw_frame_write_a_pixel <= 1'b1;
								if(drawY < (BOXV - 1'b1))
									drawY <= drawY + 1'b1;
								else begin
									blue_stop <= 1'b1;
									drawX <= 10'b0;
									drawY <= 10'b0;
								end
							end
						endcase
					end
				end*/
				WAIT_MOVE:
				begin
					the_vga_draw_frame_write_a_pixel <= 1'b0;
					step_en_in_main_blue <= 1'b0;
					step_en_in_main_red <= 1'b0;
					bullet_en_in_main_blue <= 1'b0;
					bullet_en_in_main_red <= 1'b0;
				end
				WAIT_MOVE_1: // moving things start here.
				begin
					blue_stop <= 1'b0;
					red_stop <= 1'b0;
					make_blue_box <= 1'b0;
					make_red_box <= 1'b0;
					make_flags <= 1'b0;
					flag_idx <= 3'd0;
					the_vga_draw_frame_write_a_pixel <= 1'b0;
					
					if(tank_frame_cnt == TANK_FRAME_DIV) // enable step_en if tank frame is ready to go
					begin
						step_en_in_main_blue <= 1'b1;
						step_en_in_main_red <= 1'b1;
						tank_step_active <= 1'b1;
					end
					else
					begin
						step_en_in_main_blue <= 1'b0;
						step_en_in_main_red <= 1'b0;
						tank_step_active <= 1'b0;
					end
					if(bullet_frame_cnt == BULLET_FRAME_DIV) // enable bullet_en if bullet frame is ready to go
					begin
						bullet_en_in_main_blue <= 1'b1;
						bullet_en_in_main_red <= 1'b1;
						bullet_step_active <= 1'b1;
					end
					else
					begin
						bullet_en_in_main_blue <= 1'b0;
						bullet_en_in_main_red <= 1'b0;
						bullet_step_active <= 1'b0;
					end
				end
				WAIT_MOVE_2:
				begin
					step_en_in_main_blue <= 1'b0;
					step_en_in_main_red <= 1'b0;
					bullet_en_in_main_blue <= 1'b0;
					bullet_en_in_main_red <= 1'b0;
				end
				PATIENCE: begin
					the_vga_draw_frame_write_a_pixel <= 1'b0;
					xcoor <= 10'd2;
					ycoor <= 10'd13;
					if (frame_done == 1'b0)
					begin
						tank_frame_cnt <= (tank_frame_cnt == TANK_FRAME_DIV) ? 3'd0 : tank_frame_cnt + 3'd1;
						bullet_frame_cnt <= (bullet_frame_cnt == BULLET_FRAME_DIV) ? 3'd0 : bullet_frame_cnt + 3'd1;
					end
				end
		endcase
	end
end
endmodule