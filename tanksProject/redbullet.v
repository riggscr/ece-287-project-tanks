module redbullet(input clk, input rst, input game_reset, input [9:0] redX, input [9:0] redY, input red_bullet_wire, input bullet_en_in_main_red, 
input [3:0] red_direction, input [9:0] blueX, input [9:0] blueY, input [9:0] bbx, input [9:0] bby, input bb_draw, output reg [9:0] prev_rbx, output reg [9:0] prev_rby, output reg [9:0] rbx, output reg [9:0] rby, output wire erase, 
output wire [3:0] red_bullet_direction, output reg rb_draw, output reg hit_red, output reg hit_blue);


//reg [9:0] prev_rbx;
//reg [9:0] prev_rby;

reg red_bullet_collide;

reg [3:0] red_bullet_direction_reg;
assign red_bullet_direction = red_bullet_direction_reg;

reg erase_reg;
assign erase = erase_reg;

wire hit_blue_cond =
	((red_bullet_direction_reg == 4'd2) && ((rby + 10'd1) >= blueY) && ((rby + 10'd1) < (blueY + 10'd9)) && (rbx >= blueX) && (rbx < (blueX + 10'd9))) ||
	((red_bullet_direction_reg == 4'd6) && ((rby - 10'd1) >= blueY) && ((rby - 10'd1) < (blueY + 10'd9)) && (rbx >= blueX) && (rbx < (blueX + 10'd9))) ||
	((red_bullet_direction_reg == 4'd4) && ((rbx - 10'd1) >= blueX) && ((rbx - 10'd1) < (blueX + 10'd9)) && (rby >= blueY) && (rby < (blueY + 10'd9))) ||
	((red_bullet_direction_reg == 4'd0) && ((rbx + 10'd1) >= blueX) && ((rbx + 10'd1) < (blueX + 10'd9)) && (rby >= blueY) && (rby < (blueY + 10'd9))) ||
	((red_bullet_direction_reg == 4'd7) && ((rbx + 10'd1) >= blueX) && ((rbx + 10'd1) < (blueX + 10'd9)) && ((rby - 10'd1) >= blueY) && ((rby - 10'd1) < (blueY + 10'd9))) ||
	((red_bullet_direction_reg == 4'd1) && ((rbx + 10'd1) >= blueX) && ((rbx + 10'd1) < (blueX + 10'd9)) && ((rby + 10'd1) >= blueY) && ((rby + 10'd1) < (blueY + 10'd9))) ||
	((red_bullet_direction_reg == 4'd3) && ((rbx - 10'd1) >= blueX) && ((rbx - 10'd1) < (blueX + 10'd9)) && ((rby + 10'd1) >= blueY) && ((rby + 10'd1) < (blueY + 10'd9))) ||
	((red_bullet_direction_reg == 4'd5) && ((rbx - 10'd1) >= blueX) && ((rbx - 10'd1) < (blueX + 10'd9)) && ((rby - 10'd1) >= blueY) && ((rby - 10'd1) < (blueY + 10'd9)));

wire hit_red_cond =
	((red_bullet_direction_reg == 4'd2) && ((rby + 10'd1) >= redY) && ((rby + 10'd1) < (redY + 10'd9)) && (rbx >= redX) && (rbx < (redX + 10'd9))) ||
	((red_bullet_direction_reg == 4'd6) && ((rby - 10'd1) >= redY) && ((rby - 10'd1) < (redY + 10'd9)) && (rbx >= redX) && (rbx < (redX + 10'd9))) ||
	((red_bullet_direction_reg == 4'd4) && ((rbx - 10'd1) >= redX) && ((rbx - 10'd1) < (redX + 10'd9)) && (rby >= redY) && (rby < (redY + 10'd9))) ||
	((red_bullet_direction_reg == 4'd0) && ((rbx + 10'd1) >= redX) && ((rbx + 10'd1) < (redX + 10'd9)) && (rby >= redY) && (rby < (redY + 10'd9))) ||
	((red_bullet_direction_reg == 4'd7) && ((rbx + 10'd1) >= redX) && ((rbx + 10'd1) < (redX + 10'd9)) && ((rby - 10'd1) >= redY) && ((rby - 10'd1) < (redY + 10'd9))) ||
	((red_bullet_direction_reg == 4'd1) && ((rbx + 10'd1) >= redX) && ((rbx + 10'd1) < (redX + 10'd9)) && ((rby + 10'd1) >= redY) && ((rby + 10'd1) < (redY + 10'd9))) ||
	((red_bullet_direction_reg == 4'd3) && ((rbx - 10'd1) >= redX) && ((rbx - 10'd1) < (redX + 10'd9)) && ((rby + 10'd1) >= redY) && ((rby + 10'd1) < (redY + 10'd9))) ||
	((red_bullet_direction_reg == 4'd5) && ((rbx - 10'd1) >= redX) && ((rbx - 10'd1) < (redX + 10'd9)) && ((rby - 10'd1) >= redY) && ((rby - 10'd1) < (redY + 10'd9)));

wire [7:0] left_wall_x, left_wall_y, left_wall_depth, left_wall_width;
wire [7:0] right_wall_x,  right_wall_y,  right_wall_depth,  right_wall_width;
wire [7:0] top_wall_x,    top_wall_y,    top_wall_depth,    top_wall_width;
wire [7:0] bottom_wall_x, bottom_wall_y, bottom_wall_depth, bottom_wall_width;

left_wall			lw(left_wall_x, left_wall_y, left_wall_depth, left_wall_width);
right_wall  rw(right_wall_x,  right_wall_y,  right_wall_depth,  right_wall_width);
top_wall    tw(top_wall_x,    top_wall_y,    top_wall_depth,    top_wall_width);
bottom_wall bw(bottom_wall_x, bottom_wall_y, bottom_wall_depth, bottom_wall_width);

reg [9:0] spawn_rbx;
reg [9:0] spawn_rby;
always @ (*) begin
	spawn_rbx = redX;
	spawn_rby = redY;
	case (red_direction)
		4'd0: begin spawn_rbx = redX + 10'd9; spawn_rby = redY + 10'd3; end // right
		4'd1: begin spawn_rbx = redX + 10'd8; spawn_rby = redY + 10'd8; end // southeast
		4'd2: begin spawn_rbx = redX + 10'd3; spawn_rby = redY + 10'd9; end // down
		4'd3: begin spawn_rbx = redX - 10'd1; spawn_rby = redY + 10'd8; end // southwest
		4'd4: begin spawn_rbx = redX;         spawn_rby = redY + 10'd3; end // left
		4'd5: begin spawn_rbx = redX - 10'd1; spawn_rby = redY - 10'd1; end // northwest
		4'd6: begin spawn_rbx = redX + 10'd3; spawn_rby = redY;         end // up
		4'd7: begin spawn_rbx = redX + 10'd8; spawn_rby = redY - 10'd1; end // northeast
		default: begin spawn_rbx = redX; spawn_rby = redY; end
	endcase
end

reg [9:0] next_rbx;
reg [9:0] next_rby;
always @ (*) begin
	next_rbx = rbx;
	next_rby = rby;
	case (red_bullet_direction_reg)
		4'd0: next_rbx = rbx + 10'd1;                                 // right
		4'd1: begin next_rbx = rbx + 10'd1; next_rby = rby + 10'd1; end // southeast
		4'd2: next_rby = rby + 10'd1;                                 // down
		4'd3: begin next_rbx = rbx - 10'd1; next_rby = rby + 10'd1; end // southwest
		4'd4: next_rbx = rbx - 10'd1;                                 // left
		4'd5: begin next_rbx = rbx - 10'd1; next_rby = rby - 10'd1; end // northwest
		4'd6: next_rby = rby - 10'd1;                                 // up
		4'd7: begin next_rbx = rbx + 10'd1; next_rby = rby - 10'd1; end // northeast
		default: begin next_rbx = rbx; next_rby = rby; end
	endcase
end

wire spawn_barrier_hit;
wire spawn_outline_unused;
barriers rb_spawn_barriers(.x(spawn_rbx), .y(spawn_rby), .box_size(10'd0), .is_barrier(spawn_barrier_hit), .is_outline(spawn_outline_unused));

wire barrier_hit;
wire travel_outline_unused;
barriers rb_travel_barriers(.x(next_rbx), .y(next_rby), .box_size(10'd0), .is_barrier(barrier_hit), .is_outline(travel_outline_unused));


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
			if(bullet_en_in_main_red == 1'b1)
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
		prev_rbx <= 10'd0;
		prev_rby <= 10'd0;
		erase_reg <= 1'b0;
		rbx <= 10'd0;
		rby <= 10'd0;
		rb_draw <= 1'b0;
		red_bullet_collide <= 1'b1;
		red_bullet_direction_reg <= 4'd0;
		hit_red <= 1'b0;
		hit_blue <= 1'b0;
	end
	else if(game_reset == 1'b1)
	begin
		prev_rbx <= 10'd0;
		prev_rby <= 10'd0;
		erase_reg <= 1'b0;
		rbx <= 10'd0;
		rby <= 10'd0;
		rb_draw <= 1'b0;
		red_bullet_collide <= 1'b1;
		red_bullet_direction_reg <= 4'd0;
		hit_red <= 1'b0;
		hit_blue <= 1'b0;
	end
	else
	begin
		case (S)
			START: 
			begin
				prev_rbx <= 10'd0;
				prev_rby <= 10'd0;
				rbx <= 10'd0;
				rby <= 10'd0;
				erase_reg <= 1'b0;
				rb_draw <= 1'b0;
				red_bullet_collide <= 1'b1;
				red_bullet_direction_reg <= 4'd0;
				hit_red <= 1'b0;
				hit_blue <= 1'b0;
			end
			FIRE:
			begin
				hit_red <= 1'b0;
				hit_blue <= 1'b0;
				if(red_bullet_wire == 1'b1 & red_direction == 4'd2 & red_bullet_collide == 1'b1) // down
				begin
					if((redY + 10'd9) < bottom_wall_y && !spawn_barrier_hit) begin
						rbx <= redX + 10'd3;
						rby <= redY + 10'd9;
						rb_draw <= 1'b1;
						erase_reg <= 1'b1;
						red_bullet_collide <= 1'b0;
						red_bullet_direction_reg <= red_direction;
					end
					else begin
						rb_draw <= 1'b0;
						erase_reg <= 1'b0;
						red_bullet_collide <= 1'b1;
					end
				end
				else if(red_bullet_wire == 1'b1 & red_direction == 4'd6 & red_bullet_collide == 1'b1) // up
				begin
					if(redY > (top_wall_y + 10'd2) && !spawn_barrier_hit) begin
						rbx <= redX + 10'd3;
						rby <= redY;
						rb_draw <= 1'b1;
						erase_reg <= 1'b1;
						red_bullet_collide <= 1'b0;
						red_bullet_direction_reg <= red_direction;
					end
					else begin
						rb_draw <= 1'b0;
						erase_reg <= 1'b0;
						red_bullet_collide <= 1'b1;
					end
				end
				else if(red_bullet_wire == 1'b1 & red_direction == 4'd4 & red_bullet_collide == 1'b1) // left
				begin
					if(redX > 10'd2 && !spawn_barrier_hit) begin
						rbx <= redX;
						rby <= redY + 10'd3;
						rb_draw <= 1'b1;
						erase_reg <= 1'b1;
						red_bullet_collide <= 1'b0;
						red_bullet_direction_reg <= red_direction;
					end
					else begin
						rb_draw <= 1'b0;
						erase_reg <= 1'b0;
						red_bullet_collide <= 1'b1;
					end
				end
				else if(red_bullet_wire == 1'b1 & red_direction == 4'd0 & red_bullet_collide == 1'b1) // right
				begin
					if((redX + 10'd9) < right_wall_x && !spawn_barrier_hit) begin
						rbx <= redX + 10'd9;
						rby <= redY + 10'd3;
						rb_draw <= 1'b1;
						erase_reg <= 1'b1;
						red_bullet_collide <= 1'b0;
						red_bullet_direction_reg <= red_direction;
					end
					else begin
						rb_draw <= 1'b0;
						erase_reg <= 1'b0;
						red_bullet_collide <= 1'b1;
					end
				end
				else if(red_bullet_wire == 1'b1 & red_direction == 4'd7 & red_bullet_collide == 1'b1) // northeast
				begin
					if((redX + 10'd8) < right_wall_x && redY > (top_wall_y + 10'd2) && !spawn_barrier_hit) begin
						rbx <= redX + 10'd8;
						rby <= redY - 10'd1;
						rb_draw <= 1'b1;
						erase_reg <= 1'b1;
						red_bullet_collide <= 1'b0;
						red_bullet_direction_reg <= red_direction;
					end
					else begin
						rb_draw <= 1'b0;
						erase_reg <= 1'b0;
						red_bullet_collide <= 1'b1;
					end
				end
				else if(red_bullet_wire == 1'b1 & red_direction == 4'd1 & red_bullet_collide == 1'b1) // southeast
				begin
					if((redX + 10'd8) < right_wall_x && (redY + 10'd8) < bottom_wall_y && !spawn_barrier_hit) begin
						rbx <= redX + 10'd8;
						rby <= redY + 10'd8;
						rb_draw <= 1'b1;
						erase_reg <= 1'b1;
						red_bullet_collide <= 1'b0;
						red_bullet_direction_reg <= red_direction;
					end
					else begin
						rb_draw <= 1'b0;
						erase_reg <= 1'b0;
						red_bullet_collide <= 1'b1;
					end
				end
				else if(red_bullet_wire == 1'b1 & red_direction == 4'd3 & red_bullet_collide == 1'b1) // southwest
				begin
					if(redX > 10'd2 && (redY + 10'd8) < bottom_wall_y && !spawn_barrier_hit) begin
						rbx <= redX - 10'd1;
						rby <= redY + 10'd8;
						rb_draw <= 1'b1;
						erase_reg <= 1'b1;
						red_bullet_collide <= 1'b0;
						red_bullet_direction_reg <= red_direction;
					end
					else begin
						rb_draw <= 1'b0;
						erase_reg <= 1'b0;
						red_bullet_collide <= 1'b1;
					end
				end
				else if(red_bullet_wire == 1'b1 & red_direction == 4'd5 & red_bullet_collide == 1'b1) // northwest
				begin
					if(redX > 10'd2 && redY > (top_wall_y + 10'd2) && !spawn_barrier_hit) begin
						rbx <= redX - 10'd1;
						rby <= redY - 10'd1;
						rb_draw <= 1'b1;
						erase_reg <= 1'b1;
						red_bullet_collide <= 1'b0;
						red_bullet_direction_reg <= red_direction;
					end
					else begin
						rb_draw <= 1'b0;
						erase_reg <= 1'b0;
						red_bullet_collide <= 1'b1;
					end
				end
			end
			TRAVEL:
			begin
			if(rb_draw == 1'b1) begin
				if( // Wall collisions (1x1 bullet vs. 2-pixel orange border)
					(((rbx - left_wall_x) > 10'd2)    || (red_bullet_direction_reg != 4'd4 && red_bullet_direction_reg != 4'd3 && red_bullet_direction_reg != 4'd5)) &&
					(((rbx + 10'd1) < right_wall_x)   || (red_bullet_direction_reg != 4'd0 && red_bullet_direction_reg != 4'd7 && red_bullet_direction_reg != 4'd1)) &&
					(((rby - top_wall_y) > 10'd2)     || (red_bullet_direction_reg != 4'd6 && red_bullet_direction_reg != 4'd7 && red_bullet_direction_reg != 4'd5)) &&
					(((rby + 10'd1) < bottom_wall_y)  || (red_bullet_direction_reg != 4'd2 && red_bullet_direction_reg != 4'd1 && red_bullet_direction_reg != 4'd3)) &&
					// Blue tank collisions (1x1 bullet vs. 9x9 blue tank)
					!((red_bullet_direction_reg == 4'd2) && ((rby + 10'd1) >= blueY) && ((rby + 10'd1) < (blueY + 10'd9)) && (rbx >= blueX) && (rbx < (blueX + 10'd9))) &&
					!((red_bullet_direction_reg == 4'd6) && ((rby - 10'd1) >= blueY) && ((rby - 10'd1) < (blueY + 10'd9)) && (rbx >= blueX) && (rbx < (blueX + 10'd9))) &&
					!((red_bullet_direction_reg == 4'd4) && ((rbx - 10'd1) >= blueX) && ((rbx - 10'd1) < (blueX + 10'd9)) && (rby >= blueY) && (rby < (blueY + 10'd9))) &&
					!((red_bullet_direction_reg == 4'd0) && ((rbx + 10'd1) >= blueX) && ((rbx + 10'd1) < (blueX + 10'd9)) && (rby >= blueY) && (rby < (blueY + 10'd9))) &&
					!((red_bullet_direction_reg == 4'd7) && ((rbx + 10'd1) >= blueX) && ((rbx + 10'd1) < (blueX + 10'd9)) && ((rby - 10'd1) >= blueY) && ((rby - 10'd1) < (blueY + 10'd9))) &&
					!((red_bullet_direction_reg == 4'd1) && ((rbx + 10'd1) >= blueX) && ((rbx + 10'd1) < (blueX + 10'd9)) && ((rby + 10'd1) >= blueY) && ((rby + 10'd1) < (blueY + 10'd9))) &&
					!((red_bullet_direction_reg == 4'd3) && ((rbx - 10'd1) >= blueX) && ((rbx - 10'd1) < (blueX + 10'd9)) && ((rby + 10'd1) >= blueY) && ((rby + 10'd1) < (blueY + 10'd9))) &&
					!((red_bullet_direction_reg == 4'd5) && ((rbx - 10'd1) >= blueX) && ((rbx - 10'd1) < (blueX + 10'd9)) && ((rby - 10'd1) >= blueY) && ((rby - 10'd1) < (blueY + 10'd9))) &&
					// Red tank collisions (1x1 bullet vs. 9x9 red tank)
					!((red_bullet_direction_reg == 4'd2) && ((rby + 10'd1) >= redY) && ((rby + 10'd1) < (redY + 10'd9)) && (rbx >= redX) && (rbx < (redX + 10'd9))) &&
					!((red_bullet_direction_reg == 4'd6) && ((rby - 10'd1) >= redY) && ((rby - 10'd1) < (redY + 10'd9)) && (rbx >= redX) && (rbx < (redX + 10'd9))) &&
					!((red_bullet_direction_reg == 4'd4) && ((rbx - 10'd1) >= redX) && ((rbx - 10'd1) < (redX + 10'd9)) && (rby >= redY) && (rby < (redY + 10'd9))) &&
					!((red_bullet_direction_reg == 4'd0) && ((rbx + 10'd1) >= redX) && ((rbx + 10'd1) < (redX + 10'd9)) && (rby >= redY) && (rby < (redY + 10'd9))) &&
					!((red_bullet_direction_reg == 4'd7) && ((rbx + 10'd1) >= redX) && ((rbx + 10'd1) < (redX + 10'd9)) && ((rby - 10'd1) >= redY) && ((rby - 10'd1) < (redY + 10'd9))) &&
					!((red_bullet_direction_reg == 4'd1) && ((rbx + 10'd1) >= redX) && ((rbx + 10'd1) < (redX + 10'd9)) && ((rby + 10'd1) >= redY) && ((rby + 10'd1) < (redY + 10'd9))) &&
					!((red_bullet_direction_reg == 4'd3) && ((rbx - 10'd1) >= redX) && ((rbx - 10'd1) < (redX + 10'd9)) && ((rby + 10'd1) >= redY) && ((rby + 10'd1) < (redY + 10'd9))) &&
					!((red_bullet_direction_reg == 4'd5) && ((rbx - 10'd1) >= redX) && ((rbx - 10'd1) < (redX + 10'd9)) && ((rby - 10'd1) >= redY) && ((rby - 10'd1) < (redY + 10'd9))) &&
					// Blue bullet collision (1x1 bullet vs. 1x1 blue bullet, 2px tolerance for 2px/tick movement)
					!(bb_draw && ((rbx + 10'd2) >= bbx) && ((bbx + 10'd2) >= rbx) && ((rby + 10'd2) >= bby) && ((bby + 10'd2) >= rby)) &&
					// Barrier collisions
					!barrier_hit
				) begin 
				case (red_bullet_direction_reg)
					4'd2: //down
					begin
						prev_rbx <= rbx;
						prev_rby <= rby;							
						rby <= rby + 10'd1;
					end
					4'd6: //up
					begin
						prev_rbx <= rbx;
						prev_rby <= rby;
						rby <= rby - 10'd1;
					end
					4'd4: //left
					begin
						prev_rbx <= rbx;
						prev_rby <= rby;
						rbx <= rbx - 10'd1;
					end
					4'd0: //right
					begin
						prev_rbx <= rbx;
						prev_rby <= rby;
						rbx <= rbx + 10'd1;
					end
					4'd7: //northeast
					begin
						prev_rbx <= rbx;
						prev_rby <= rby;
						rbx <= rbx + 10'd1;
						rby <= rby - 10'd1;
					end
					4'd1: //southeast
					begin
						prev_rbx <= rbx;
						prev_rby <= rby;
						rbx <= rbx + 10'd1;
						rby <= rby + 10'd1;
					end
					4'd3: //southwest
					begin
						prev_rbx <= rbx;
						prev_rby <= rby;
						rbx <= rbx - 10'd1;
						rby <= rby + 10'd1;
					end
					4'd5: //northwest
					begin
						prev_rbx <= rbx;
						prev_rby <= rby;
						rbx <= rbx - 10'd1;
						rby <= rby - 10'd1;
					end
				endcase
				end
				else
				begin
					rb_draw <= 1'b0;
					red_bullet_collide <= 1'b1;
					prev_rbx <= rbx;
					prev_rby <= rby;
					hit_red <= hit_red_cond;
					hit_blue <= hit_blue_cond;
				end
			end
			else
			begin
				prev_rbx <= 10'd0;
				prev_rby <= 10'd0;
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