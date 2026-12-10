# FPGA Tank Battle Game

A two-player, 8-directional tank battle game implemented in Verilog for an FPGA. Players navigate a 160×120 arena, rotate and drive their tanks, and fire projectiles with real-time wall, tank, and bullet collision detection.

<!-- Optional: Add a photo of your FPGA + VGA monitor setup here -->
<!-- ![Gameplay Demo](path/to/image.png) -->

## Features
- **8-Directional Tank Movement:** Smooth clockwise/counter-clockwise rotation with spin cooldown and forward driving.
- **Projectile & Collision System:** Real-time collision detection between tanks, bullets, and arena walls, including hit flags for scoring/resetting.
- **Custom Sprite Rendering:** Hardware-rendered sprites for 8-directional tanks and a 6×7 flag objective.
- **Hardware Input Debouncing:** Built-in 100-cycle debouncer for 18 physical FPGA switches (`SW[17:0]`).

## How to Build and Run
1. **Clone the repository:**
2. **Open vga_driver_to_frame_buf.qpf in Quartus**
3. **Import pin assignments:** either the pin planner or the .qsf file from the project
4. **Compile**
5. **Program the FPGA**
6. **Flip SW[0] high:** This starts the game

## Authors ##
Charlie Riggs and Michael Elsass
