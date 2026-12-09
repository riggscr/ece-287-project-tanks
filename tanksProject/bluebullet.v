module bluebullet(input clk, input rst, input game_reset, input [9:0] blueX, input [9:0] blueY, input blue_bullet_wire, input bullet_en_in_main_blue, 
input [3:0] blue_direction, input [9:0] redX, input [9:0] redY, input [9:0] rbx, input [9:0] rby, input rb_draw, output reg [9:0] prev_bbx, output reg [9:0] prev_bby, output reg [9:0] bbx, output reg [9:0] bby, output wire erase, 
output wire [3:0] blue_bullet_direction, output reg bb_draw, output reg hit_red, output reg hit_blue);


//reg [9:0] prev_bbx;
//reg [9:0] prev_bby;

reg blue_bullet_collide;

reg [3:0] blue_bullet_direction_reg;
assign blue_bullet_direction = blue_bullet_direction_reg;

reg erase_reg;
assign erase = erase_reg;

wire hit_red_cond =
	((blue_bullet_direction_reg == 4'd2) && ((bby + 10'd1) >= redY) && ((bby + 10'd1) < (redY + 10'd9)) && (bbx >= redX) && (bbx < (redX + 10'd9))) ||
	((blue_bullet_direction_reg == 4'd6) && ((bby - 10'd1) >= redY) && ((bby - 10'd1) < (redY + 10'd9)) && (bbx >= redX) && (bbx < (redX + 10'd9))) ||
	((blue_bullet_direction_reg == 4'd4) && ((bbx - 10'd1) >= redX) && ((bbx - 10'd1) < (redX + 10'd9)) && (bby >= redY) && (bby < (redY + 10'd9))) ||
	((blue_bullet_direction_reg == 4'd0) && ((bbx + 10'd1) >= redX) && ((bbx + 10'd1) < (redX + 10'd9)) && (bby >= redY) && (bby < (redY + 10'd9))) ||
	((blue_bullet_direction_reg == 4'd7) && ((bbx + 10'd1) >= redX) && ((bbx + 10'd1) < (redX + 10'd9)) && ((bby - 10'd1) >= redY) && ((bby - 10'd1) < (redY + 10'd9))) ||
	((blue_bullet_direction_reg == 4'd1) && ((bbx + 10'd1) >= redX) && ((bbx + 10'd1) < (redX + 10'd9)) && ((bby + 10'd1) >= redY) && ((bby + 10'd1) < (redY + 10'd9))) ||
	((blue_bullet_direction_reg == 4'd3) && ((bbx - 10'd1) >= redX) && ((bbx - 10'd1) < (redX + 10'd9)) && ((bby + 10'd1) >= redY) && ((bby + 10'd1) < (redY + 10'd9))) ||
	((blue_bullet_direction_reg == 4'd5) && ((bbx - 10'd1) >= redX) && ((bbx - 10'd1) < (redX + 10'd9)) && ((bby - 10'd1) >= redY) && ((bby - 10'd1) < (redY + 10'd9)));

wire hit_blue_cond =
	((blue_bullet_direction_reg == 4'd2) && ((bby + 10'd1) >= blueY) && ((bby + 10'd1) < (blueY + 10'd9)) && (bbx >= blueX) && (bbx < (blueX + 10'd9))) ||
	((blue_bullet_direction_reg == 4'd6) && ((bby - 10'd1) >= blueY) && ((bby - 10'd1) < (blueY + 10'd9)) && (bbx >= blueX) && (bbx < (blueX + 10'd9))) ||
	((blue_bullet_direction_reg == 4'd4) && ((bbx - 10'd1) >= blueX) && ((bbx - 10'd1) < (blueX + 10'd9)) && (bby >= blueY) && (bby < (blueY + 10'd9))) ||
	((blue_bullet_direction_reg == 4'd0) && ((bbx + 10'd1) >= blueX) && ((bbx + 10'd1) < (blueX + 10'd9)) && (bby >= blueY) && (bby < (blueY + 10'd9))) ||
	((blue_bullet_direction_reg == 4'd7) && ((bbx + 10'd1) >= blueX) && ((bbx + 10'd1) < (blueX + 10'd9)) && ((bby - 10'd1) >= blueY) && ((bby - 10'd1) < (blueY + 10'd9))) ||
	((blue_bullet_direction_reg == 4'd1) && ((bbx + 10'd1) >= blueX) && ((bbx + 10'd1) < (blueX + 10'd9)) && ((bby + 10'd1) >= blueY) && ((bby + 10'd1) < (blueY + 10'd9))) ||
	((blue_bullet_direction_reg == 4'd3) && ((bbx - 10'd1) >= blueX) && ((bbx - 10'd1) < (blueX + 10'd9)) && ((bby + 10'd1) >= blueY) && ((bby + 10'd1) < (blueY + 10'd9))) ||
	((blue_bullet_direction_reg == 4'd5) && ((bbx - 10'd1) >= blueX) && ((bbx - 10'd1) < (blueX + 10'd9)) && ((bby - 10'd1) >= blueY) && ((bby - 10'd1) < (blueY + 10'd9)));

wire [7:0] left_wall_x, left_wall_y, left_wall_depth, left_wall_width;
wire [7:0] right_wall_x,  right_wall_y,  right_wall_depth,  right_wall_width;
wire [7:0] top_wall_x,    top_wall_y,    top_wall_depth,    top_wall_width;
wire [7:0] bottom_wall_x, bottom_wall_y, bottom_wall_depth, bottom_wall_width;

left_wall			lw(left_wall_x, left_wall_y, left_wall_depth, left_wall_width);
right_wall  rw(right_wall_x,  right_wall_y,  right_wall_depth,  right_wall_width);
top_wall    tw(top_wall_x,    top_wall_y,    top_wall_depth,    top_wall_width);
bottom_wall bw(bottom_wall_x, bottom_wall_y, bottom_wall_depth, bottom_wall_width);


//used for checking bullet collision on spawn
reg [9:0] spawn_bbx;
reg [9:0] spawn_bby;
always @ (*) begin
	spawn_bbx = blueX;
	spawn_bby = blueY;
	case (blue_direction)
		4'd0: begin spawn_bbx = blueX + 10'd9; spawn_bby = blueY + 10'd3; end // right
		4'd1: begin spawn_bbx = blueX + 10'd8; spawn_bby = blueY + 10'd8; end // southeast
		4'd2: begin spawn_bbx = blueX + 10'd3; spawn_bby = blueY + 10'd9; end // down
		4'd3: begin spawn_bbx = blueX - 10'd1; spawn_bby = blueY + 10'd8; end // southwest
		4'd4: begin spawn_bbx = blueX;         spawn_bby = blueY + 10'd3; end // left
		4'd5: begin spawn_bbx = blueX - 10'd1; spawn_bby = blueY - 10'd1; end // northwest
		4'd6: begin spawn_bbx = blueX + 10'd3; spawn_bby = blueY;         end // up
		4'd7: begin spawn_bbx = blueX + 10'd8; spawn_bby = blueY - 10'd1; end // northeast
		default: begin spawn_bbx = blueX; spawn_bby = blueY; end
	endcase
end

//code for the future position of the bullet
reg [9:0] next_bbx;
reg [9:0] next_bby;
always @ (*) begin
	next_bbx = bbx;
	next_bby = bby;
	case (blue_bullet_direction_reg)
		4'd0: next_bbx = bbx + 10'd1;                                 // right
		4'd1: begin next_bbx = bbx + 10'd1; next_bby = bby + 10'd1; end // southeast
		4'd2: next_bby = bby + 10'd1;                                 // down
		4'd3: begin next_bbx = bbx - 10'd1; next_bby = bby + 10'd1; end // southwest
		4'd4: next_bbx = bbx - 10'd1;                                 // left
		4'd5: begin next_bbx = bbx - 10'd1; next_bby = bby - 10'd1; end // northwest
		4'd6: next_bby = bby - 10'd1;                                 // up
		4'd7: begin next_bbx = bbx + 10'd1; next_bby = bby - 10'd1; end // northeast
		default: begin next_bbx = bbx; next_bby = bby; end
	endcase
end

wire spawn_barrier_hit;
wire spawn_outline_unused;
barriers bb_spawn_barriers(.x(spawn_bbx), .y(spawn_bby), .box_size(10'd0), .is_barrier(spawn_barrier_hit), .is_outline(spawn_outline_unused));

wire barrier_hit;
wire travel_outline_unused;
barriers bb_travel_barriers(.x(next_bbx), .y(next_bby), .box_size(10'd0), .is_barrier(barrier_hit), .is_outline(travel_outline_unused));


reg [2:0] S;
reg [2:0] NS;

parameter
				START = 3'd0,
				FIRE = 3'd1,
				TRAVEL = 3'd3,
				DONE = 3'd4;
				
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
		FIRE: NS = TRAVEL;
		TRAVEL :	NS = DONE;
		DONE:
		begin
			if(bullet_en_in_main_blue == 1'b1)
					NS = FIRE;
				else
					NS = DONE;
		end
		default : NS = START;
	endcase
end

always @ (posedge clk or negedge rst)
begin
	if(rst == 1'b0)
	begin
		prev_bbx <= 10'd0;
		prev_bby <= 10'd0;
		erase_reg <= 1'b0;
		bbx <= 10'd0;
		bby <= 10'd0;
		bb_draw <= 1'b0;
		blue_bullet_collide <= 1'b1;
		blue_bullet_direction_reg <= 4'd0;
		hit_red <= 1'b0;
		hit_blue <= 1'b0;
	end
	else if(game_reset == 1'b1)
	begin
		prev_bbx <= 10'd0;
		prev_bby <= 10'd0;
		erase_reg <= 1'b0;
		bbx <= 10'd0;
		bby <= 10'd0;
		bb_draw <= 1'b0;
		blue_bullet_collide <= 1'b1;
		blue_bullet_direction_reg <= 4'd0;
		hit_red <= 1'b0;
		hit_blue <= 1'b0;
	end
	else
	begin
		case (S)
			START: 
			begin
				prev_bbx <= 10'd0;
				prev_bby <= 10'd0;
				bbx <= 10'd0;
				bby <= 10'd0;
				erase_reg <= 1'b0;
				bb_draw <= 1'b0;
				blue_bullet_collide <= 1'b1;
				blue_bullet_direction_reg <= 4'd0;
				hit_red <= 1'b0;
				hit_blue <= 1'b0;
			end
			FIRE:
			begin
				hit_red <= 1'b0;
				hit_blue <= 1'b0;
				if(blue_bullet_wire == 1'b1 & blue_direction == 4'd2 & blue_bullet_collide == 1'b1) // down
				begin
					if((blueY + 10'd9) < bottom_wall_y && !spawn_barrier_hit) begin
						bbx <= blueX + 10'd3;
						bby <= blueY + 10'd9;
						bb_draw <= 1'b1;
						erase_reg <= 1'b1;
						blue_bullet_collide <= 1'b0;
						blue_bullet_direction_reg <= blue_direction;
					end
					else begin
						bb_draw <= 1'b0;
						erase_reg <= 1'b0;
						blue_bullet_collide <= 1'b1;
					end
				end
				else if(blue_bullet_wire == 1'b1 & blue_direction == 4'd6 & blue_bullet_collide == 1'b1) // up
				begin
					if(blueY > (top_wall_y + 10'd2) && !spawn_barrier_hit) begin
						bbx <= blueX + 10'd3;
						bby <= blueY;
						bb_draw <= 1'b1;
						erase_reg <= 1'b1;
						blue_bullet_collide <= 1'b0;
						blue_bullet_direction_reg <= blue_direction;
					end
					else begin
						bb_draw <= 1'b0;
						erase_reg <= 1'b0;
						blue_bullet_collide <= 1'b1;
					end
				end
				else if(blue_bullet_wire == 1'b1 & blue_direction == 4'd4 & blue_bullet_collide == 1'b1) // left
				begin
					if(blueX > 10'd2 && !spawn_barrier_hit) begin
						bbx <= blueX;
						bby <= blueY + 10'd3;
						bb_draw <= 1'b1;
						erase_reg <= 1'b1;
						blue_bullet_collide <= 1'b0;
						blue_bullet_direction_reg <= blue_direction;
					end
					else begin
						bb_draw <= 1'b0;
						erase_reg <= 1'b0;
						blue_bullet_collide <= 1'b1;
					end
				end
				else if(blue_bullet_wire == 1'b1 & blue_direction == 4'd0 & blue_bullet_collide == 1'b1) // right
				begin
					if((blueX + 10'd9) < right_wall_x && !spawn_barrier_hit) begin
						bbx <= blueX + 10'd9;
						bby <= blueY + 10'd3;
						bb_draw <= 1'b1;
						erase_reg <= 1'b1;
						blue_bullet_collide <= 1'b0;
						blue_bullet_direction_reg <= blue_direction;
					end
					else begin
						bb_draw <= 1'b0;
						erase_reg <= 1'b0;
						blue_bullet_collide <= 1'b1;
					end
				end
				else if(blue_bullet_wire == 1'b1 & blue_direction == 4'd7 & blue_bullet_collide == 1'b1) // northeast
				begin
					if((blueX + 10'd8) < right_wall_x && blueY > (top_wall_y + 10'd2) && !spawn_barrier_hit) begin
						bbx <= blueX + 10'd8;
						bby <= blueY - 10'd1;
						bb_draw <= 1'b1;
						erase_reg <= 1'b1;
						blue_bullet_collide <= 1'b0;
						blue_bullet_direction_reg <= blue_direction;
					end
					else begin
						bb_draw <= 1'b0;
						erase_reg <= 1'b0;
						blue_bullet_collide <= 1'b1;
					end
				end
				else if(blue_bullet_wire == 1'b1 & blue_direction == 4'd1 & blue_bullet_collide == 1'b1) // southeast
				begin
					if((blueX + 10'd8) < right_wall_x && (blueY + 10'd8) < bottom_wall_y && !spawn_barrier_hit) begin
						bbx <= blueX + 10'd8;
						bby <= blueY + 10'd8;
						bb_draw <= 1'b1;
						erase_reg <= 1'b1;
						blue_bullet_collide <= 1'b0;
						blue_bullet_direction_reg <= blue_direction;
					end
					else begin
						bb_draw <= 1'b0;
						erase_reg <= 1'b0;
						blue_bullet_collide <= 1'b1;
					end
				end
				else if(blue_bullet_wire == 1'b1 & blue_direction == 4'd3 & blue_bullet_collide == 1'b1) // southwest
				begin
					if(blueX > 10'd2 && (blueY + 10'd8) < bottom_wall_y && !spawn_barrier_hit) begin
						bbx <= blueX - 10'd1;
						bby <= blueY + 10'd8;
						bb_draw <= 1'b1;
						erase_reg <= 1'b1;
						blue_bullet_collide <= 1'b0;
						blue_bullet_direction_reg <= blue_direction;
					end
					else begin
						bb_draw <= 1'b0;
						erase_reg <= 1'b0;
						blue_bullet_collide <= 1'b1;
					end
				end
				else if(blue_bullet_wire == 1'b1 & blue_direction == 4'd5 & blue_bullet_collide == 1'b1) // northwest
				begin
					if(blueX > 10'd2 && blueY > (top_wall_y + 10'd2) && !spawn_barrier_hit) begin
						bbx <= blueX - 10'd1;
						bby <= blueY - 10'd1;
						bb_draw <= 1'b1;
						erase_reg <= 1'b1;
						blue_bullet_collide <= 1'b0;
						blue_bullet_direction_reg <= blue_direction;
					end
					else begin
						bb_draw <= 1'b0;
						erase_reg <= 1'b0;
						blue_bullet_collide <= 1'b1;
					end
				end
			end
			TRAVEL:
			begin
			if(bb_draw == 1'b1) begin
				if( // Wall collisions (1x1 bullet vs. 2-pixel orange border)
					(((bbx - left_wall_x) > 10'd2)    || (blue_bullet_direction_reg != 4'd4 && blue_bullet_direction_reg != 4'd3 && blue_bullet_direction_reg != 4'd5)) &&
					(((bbx + 10'd1) < right_wall_x)   || (blue_bullet_direction_reg != 4'd0 && blue_bullet_direction_reg != 4'd7 && blue_bullet_direction_reg != 4'd1)) &&
					(((bby - top_wall_y) > 10'd2)     || (blue_bullet_direction_reg != 4'd6 && blue_bullet_direction_reg != 4'd7 && blue_bullet_direction_reg != 4'd5)) &&
					(((bby + 10'd1) < bottom_wall_y)  || (blue_bullet_direction_reg != 4'd2 && blue_bullet_direction_reg != 4'd1 && blue_bullet_direction_reg != 4'd3)) &&
					// Red tank collisions (1x1 bullet vs. 9x9 red tank)
					!((blue_bullet_direction_reg == 4'd2) && ((bby + 10'd1) >= redY) && ((bby + 10'd1) < (redY + 10'd9)) && (bbx >= redX) && (bbx < (redX + 10'd9))) &&
					!((blue_bullet_direction_reg == 4'd6) && ((bby - 10'd1) >= redY) && ((bby - 10'd1) < (redY + 10'd9)) && (bbx >= redX) && (bbx < (redX + 10'd9))) &&
					!((blue_bullet_direction_reg == 4'd4) && ((bbx - 10'd1) >= redX) && ((bbx - 10'd1) < (redX + 10'd9)) && (bby >= redY) && (bby < (redY + 10'd9))) &&
					!((blue_bullet_direction_reg == 4'd0) && ((bbx + 10'd1) >= redX) && ((bbx + 10'd1) < (redX + 10'd9)) && (bby >= redY) && (bby < (redY + 10'd9))) &&
					!((blue_bullet_direction_reg == 4'd7) && ((bbx + 10'd1) >= redX) && ((bbx + 10'd1) < (redX + 10'd9)) && ((bby - 10'd1) >= redY) && ((bby - 10'd1) < (redY + 10'd9))) &&
					!((blue_bullet_direction_reg == 4'd1) && ((bbx + 10'd1) >= redX) && ((bbx + 10'd1) < (redX + 10'd9)) && ((bby + 10'd1) >= redY) && ((bby + 10'd1) < (redY + 10'd9))) &&
					!((blue_bullet_direction_reg == 4'd3) && ((bbx - 10'd1) >= redX) && ((bbx - 10'd1) < (redX + 10'd9)) && ((bby + 10'd1) >= redY) && ((bby + 10'd1) < (redY + 10'd9))) &&
					!((blue_bullet_direction_reg == 4'd5) && ((bbx - 10'd1) >= redX) && ((bbx - 10'd1) < (redX + 10'd9)) && ((bby - 10'd1) >= redY) && ((bby - 10'd1) < (redY + 10'd9))) &&
					// Blue tank collisions (1x1 bullet vs. 9x9 blue tank)
					!((blue_bullet_direction_reg == 4'd2) && ((bby + 10'd1) >= blueY) && ((bby + 10'd1) < (blueY + 10'd9)) && (bbx >= blueX) && (bbx < (blueX + 10'd9))) &&
					!((blue_bullet_direction_reg == 4'd6) && ((bby - 10'd1) >= blueY) && ((bby - 10'd1) < (blueY + 10'd9)) && (bbx >= blueX) && (bbx < (blueX + 10'd9))) &&
					!((blue_bullet_direction_reg == 4'd4) && ((bbx - 10'd1) >= blueX) && ((bbx - 10'd1) < (blueX + 10'd9)) && (bby >= blueY) && (bby < (blueY + 10'd9))) &&
					!((blue_bullet_direction_reg == 4'd0) && ((bbx + 10'd1) >= blueX) && ((bbx + 10'd1) < (blueX + 10'd9)) && (bby >= blueY) && (bby < (blueY + 10'd9))) &&
					!((blue_bullet_direction_reg == 4'd7) && ((bbx + 10'd1) >= blueX) && ((bbx + 10'd1) < (blueX + 10'd9)) && ((bby - 10'd1) >= blueY) && ((bby - 10'd1) < (blueY + 10'd9))) &&
					!((blue_bullet_direction_reg == 4'd1) && ((bbx + 10'd1) >= blueX) && ((bbx + 10'd1) < (blueX + 10'd9)) && ((bby + 10'd1) >= blueY) && ((bby + 10'd1) < (blueY + 10'd9))) &&
					!((blue_bullet_direction_reg == 4'd3) && ((bbx - 10'd1) >= blueX) && ((bbx - 10'd1) < (blueX + 10'd9)) && ((bby + 10'd1) >= blueY) && ((bby + 10'd1) < (blueY + 10'd9))) &&
					!((blue_bullet_direction_reg == 4'd5) && ((bbx - 10'd1) >= blueX) && ((bbx - 10'd1) < (blueX + 10'd9)) && ((bby - 10'd1) >= blueY) && ((bby - 10'd1) < (blueY + 10'd9))) &&
					// Red bullet collision (1x1 bullet vs. 1x1 red bullet, 2px tolerance for 2px/tick movement)
					!(rb_draw && ((bbx + 10'd2) >= rbx) && ((rbx + 10'd2) >= bbx) && ((bby + 10'd2) >= rby) && ((rby + 10'd2) >= bby)) &&
					// Barrier collisions
					!barrier_hit
				) begin 
				case (blue_bullet_direction_reg)
					4'd2: //down
					begin
						prev_bbx <= bbx;
						prev_bby <= bby;							
						bby <= bby + 10'd1;
					end
					4'd6: //up
					begin
						prev_bbx <= bbx;
						prev_bby <= bby;
						bby <= bby - 10'd1;
					end
					4'd4: //left
					begin
						prev_bbx <= bbx;
						prev_bby <= bby;
						bbx <= bbx - 10'd1;
					end
					4'd0: //right
					begin
						prev_bbx <= bbx;
						prev_bby <= bby;
						bbx <= bbx + 10'd1;
					end
					4'd7: //northeast
					begin
						prev_bbx <= bbx;
						prev_bby <= bby;
						bbx <= bbx + 10'd1;
						bby <= bby - 10'd1;
					end
					4'd1: //southeast
					begin
						prev_bbx <= bbx;
						prev_bby <= bby;
						bbx <= bbx + 10'd1;
						bby <= bby + 10'd1;
					end
					4'd3: //southwest
					begin
						prev_bbx <= bbx;
						prev_bby <= bby;
						bbx <= bbx - 10'd1;
						bby <= bby + 10'd1;
					end
					4'd5: //northwest
					begin
						prev_bbx <= bbx;
						prev_bby <= bby;
						bbx <= bbx - 10'd1;
						bby <= bby - 10'd1;
					end
				endcase
				end
				else
				begin
					bb_draw <= 1'b0;
					blue_bullet_collide <= 1'b1;
					prev_bbx <= bbx;
					prev_bby <= bby;
					hit_red <= hit_red_cond;
					hit_blue <= hit_blue_cond;
				end
			end			
			else
			begin
				prev_bbx <= 10'd0;
				prev_bby <= 10'd0;
				hit_red <= 1'b0;
				hit_blue <= 1'b0;
			end
			end
			DONE:
			begin
				erase_reg <= 1'b0;
				hit_red <= 1'b0;
				hit_blue <= 1'b0;
			end
			default :
			begin
				erase_reg <= 1'b0;
				hit_red <= 1'b0;
				hit_blue <= 1'b0;
			end
		endcase
	end
end

endmodule