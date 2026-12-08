# FPGA Tank Battle Game

A two-player, 8-directional tank battle game implemented in Verilog for an FPGA. Players navigate a 160×120 arena, rotate and drive their tanks, and fire projectiles with real-time wall, tank, and bullet collision detection.

<!-- Optional: Add a photo of your FPGA + VGA monitor setup here -->
<!-- ![Gameplay Demo](path/to/image.png) -->

## Features
- **8-Directional Tank Movement:** Smooth clockwise/counter-clockwise rotation with spin cooldown and forward driving.
- **Projectile & Collision System:** Real-time collision detection between tanks, bullets, and arena walls, including hit flags for scoring/resetting.
- **Custom Sprite Rendering:** Hardware-rendered sprites for 8-directional tanks and a 6×7 flag objective.

## How to Build and Run
1. **Clone the repository:**
   Open "vga_driver_to_frame_buf.qpf" in Quartus and set as the top-level entity.
3. **Add all the .v files into the project**
4. **Plug in the Keyboard into the PS/2 port:** Turn off FPGA, Plug in the Keyboard, Turn on FPGA.
5. **Assign all of the FPGA pins:**
   Given sof file, PS/2 clock,
   PS/2 data,
   FPGA clock,
   LED[9:0],
   Reset SW[0].
6. **Compile**
7. **Program the FPGA:**
     Use the Quartus Programmer
   
## Controls ##
   See the Wiki
## Authors ##
   Charlie Riggs and Michael Elsass
