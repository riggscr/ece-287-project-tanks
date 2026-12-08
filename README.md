# FPGA Tank Battle Game

A two-player, 8-directional tank battle game implemented in Verilog for an FPGA. Players navigate a 160×120 arena, rotate and drive their tanks, and fire projectiles with real-time wall, tank, and bullet collision detection.

<!-- Optional: Add a photo of your FPGA + VGA monitor setup here -->
<!-- ![Gameplay Demo](path/to/image.png) -->

## Features
- **8-Directional Tank Movement:** Smooth clockwise/counter-clockwise rotation with spin cooldown and forward driving.
- **Projectile & Collision System:** Real-time collision detection between tanks, bullets, and arena walls, including hit flags for scoring/resetting.
- **Custom Sprite Rendering:** Hardware-rendered sprites for 8-directional tanks and a 6×7 flag objective.
- **Hardware Input Debouncing:** Built-in 100-cycle debouncer for 18 physical FPGA switches (`SW[17:0]`).

## Hardware & Software Requirements
- **FPGA Board:** [e.g., Terasic DE2-115 (Cyclone IV)]
- **Display:** VGA Monitor
- **Input:** [e.g., PS/2 Keyboard / On-board Switches `SW[17:0]` and `KEY`]
- **Software:** [e.g., Intel Quartus Prime Lite Edition]

## Repository Structure

| File / Module | Description |
| :--- | :--- |
| `[top_level.v]` | Top-level module connecting VGA output, game state, inputs, and submodules. |
| `Blue_Tank.v` | State machine for Blue Tank rotation, movement, and wall/Red Tank collisions. |
| `bluebullet.v` | State machine for Blue Tank firing, bullet travel, and hit detection (`hit_red`, `hit_blue`). |
| `btankmap.v` | Combinational sprite map for rendering the Blue Tank in all 8 directions. |
| `bottom_wall.v` | Arena boundary parameters for the bottom wall (paired with `top_wall`, `left_wall`, `right_wall`). |
| `flagmap.v` | Combinational sprite map for rendering the 6×7 flag sprite. |
| `debounce_switches.v` | Debounces `SW[17:0]` inputs to prevent switch bounce glitches. |
| `[Red_Tank / VGA / etc.]` | *[Add your remaining project files here]* |

## How to Build and Run
1. **Clone the repository:**
   ```bash
   git clone <your-repo-url>
   cd <your-repo-folder>
