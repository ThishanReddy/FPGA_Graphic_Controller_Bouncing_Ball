# Bouncing Ball Animation on OLED Display (FPGA)

A digital VLSI implementation of a bouncing ball animation displayed on an OLED screen using FPGA. The project demonstrates modular hardware design with SPI communication, clock management, and real-time graphics rendering.

## Features

- **Animated Bouncing Ball**: Circular ball that bounces off screen borders with physics simulation
- **Color Cycling**: Ball changes color on each bounce (6 colors: red, green, blue, yellow, magenta, cyan)
- **OLED Driver**: Complete SPI-based driver for 96×64 OLED display with initialization sequence
- **Parameterizable**: Ball size, animation speed, and color palette easily configurable
- **Modular Design**: Separate modules for clock division, animation logic, and display control

## Hardware Requirements

- **FPGA Board**: Tested on Xilinx boards (update pin assignments for your board)
- **OLED Display**: SSD1331 RGB OLED 96×64 pixels
- **Clock**: 100 MHz input clock
- **Voltage**: 3.3V LVCMOS I/O

## Project Structure

```
bouncing-ball-fpga/
├── src/
│   ├── TopLevel.v              # Top-level module instantiating all components
│   ├── clock_divider.v         # Parameterizable clock divider (100MHz → 6.25MHz)
│   ├── Bouncing_Circular_Ball.v # Animation logic with ball physics
│   └── Oled_Display.v          # OLED driver with SPI and initialization
├── constraints/
│   └── pins.xdc                # Pin assignments for Vivado
├── README.md
├── LICENSE
└── .gitignore
```

## Module Descriptions

### TopLevel.v
Instantiates and connects all modules:
- Divides 100 MHz clock to 6.25 MHz for OLED communication
- Manages pixel data flow between ball animation and display modules

### clock_divider.v
- Generic parameterizable clock divider
- Default: divides by 8 (100 MHz → 12.5 MHz toggle rate → 6.25 MHz output)

### Bouncing_Circular_Ball.v
- Generates pixel data for bouncing ball animation
- Parameters: WIDTH (96), HEIGHT (64), BALLSIZE (6), BORDER (2)
- Ball logic: position, velocity, collision detection, color cycling
- Frame divider for animation speed (currently ~4Hz at default settings)

### Oled_Display.v
- Complete OLED SSD1331 driver implementation
- 24-state FSM for initialization sequence
- SPI master for command and pixel data transmission
- Frame synchronization at 60 Hz

## Getting Started

### 1. Clone the Repository
```bash
git clone https://github.com/YOUR_USERNAME/bouncing-ball-fpga.git
cd bouncing-ball-fpga
```

### 2. Update Pin Assignments
Edit `constraints/pins.xdc` with your board's pin configuration:
```
set_property PACKAGE_PIN <YOUR_PIN> [get_ports clk]
set_property PACKAGE_PIN <YOUR_PIN> [get_ports reset]
# ... update all OLED pins
```

### 3. Create Vivado Project
```bash
# In Vivado:
# 1. Create new project
# 2. Add all .v files from src/ directory
# 3. Add constraints from constraints/pins.xdc
# 4. Set TopLevel as the top module
```

### 4. Synthesize & Implement
```
Run Synthesis → Run Implementation → Generate Bitstream
```

### 5. Program FPGA
```
Open Hardware Manager → Auto Connect → Program Device
```

## SPI Pin Mapping

| Signal | Function | Default Pin | Notes |
|--------|----------|-------------|-------|
| clk | Input clock (100 MHz) | F14 | Update for your board |
| reset | Active high reset | J2 | Update for your board |
| sclk | SPI clock | N4 | OLED clock signal |
| sdin | SPI data | T3 | OLED MOSI |
| cs | Chip select | R4 | Active low |
| d_cn | Data/Command select | L5 | 1=data, 0=command |
| resn | OLED reset (active low) | M4 | Pull low to reset |
| vccen | VCC enable | K4 | Power supply control |
| pmoden | PMODxEN pin | L4 | Usually tied to VCC |

## Customization

### Change Ball Speed
In `Bouncing_Circular_Ball.v`, modify the frame divider:
```verilog
if (frame_div == 250000) begin  // Increase for slower animation
```

### Change Ball Size
In `TopLevel.v` or instantiation:
```verilog
#(.BALLSIZE(8))  // Default is 6
```

### Add More Colors
In `Bouncing_Circular_Ball.v`, add to `ball_colors` array and update `NUM_COLORS`.

## Display Timing

- **Input Clock**: 100 MHz
- **OLED Clock**: 6.25 MHz (divided by 8)
- **Frame Rate**: 60 Hz (one full screen per ~16.7 ms)
- **Animation Speed**: ~4 Hz (adjustable via frame_div)

## Known Limitations

- Pin assignments are board-specific—verify for your FPGA
- OLED driver tailored for SSD1331; may need modification for other displays
- Animation speed depends on clock frequency; adjust `frame_div` for different base clocks

## Simulation

To run behavioral simulation in Vivado:
1. Create a testbench (example provided in documentation)
2. Run simulation for 1-2 seconds to observe initialization and animation

## Future Improvements

- [ ] Add testbench with directed tests
- [ ] Support for different OLED resolutions
- [ ] Adjustable animation parameters via input ports
- [ ] Multiple bouncing objects
- [ ] Sound/audio output integration

## License

This project is licensed under the MIT License - see LICENSE file for details.

## Acknowledgments

- SSD1331 OLED controller datasheet
- Xilinx FPGA design guides
- Digital VLSI design best practices

## Support

For issues, questions, or improvements:
1. Check existing GitHub issues
2. Create a new issue with detailed description
3. Include board model and any error messages

---

**Happy building!** 🚀

Developed as a hands-on VLSI/FPGA learning project.
