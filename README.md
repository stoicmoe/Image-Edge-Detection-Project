# Image Edge Detection Project

10x10 grayscale line detection with the Prewitt filter on a Terasic DE10-Lite (Intel MAX 10, 10M50DAF484C7G).
CSEN 605 / ELCT B401 Digital System Design, Winter 2026.

The circuit finds a straight line in a 10x10 image and shows its start and end pixel
(row, column) on the 7-segment displays.

## File structure

```
src/                     VHDL design (the hardware itself)
  edge_pkg.vhd           shared types, constants and TEST_IMAGE (the image you can edit)
  image_selector.vhd     picks one of 8 images with SW2..SW0
  window_extractor.vhd   takes the 3x3 pixels around the current pixel
  prewitt_unit.vhd       computes the Prewitt gradients Gx and Gy for that 3x3 window
  threshold_unit.vhd     pass 1: finds the strongest gradient; threshold = half of it
  edge_map_store.vhd     pass 2: stores which pixels are edges (above the threshold)
  start_finder.vhd       finds the start point of the line from the edge map
  end_finder.vhd         finds the end point of the line from the edge map
  seg7_display.vhd       turns the coordinates into 7-segment patterns
  control_fsm.vhd        state machine that steps through the pixels and the two passes
  edge_top.vhd           top level: connects all blocks to the board pins
quartus/                 Quartus project (open this to compile)
  edge_top.qpf           project file: double-click it to open the project
  edge_top.qsf           settings: chip type, list of source files, all pin assignments
  edge_top.sdc           timing constraint: the 50 MHz clock
sim/
  tb_edge_top.vhd        testbench: runs all 8 images and prints what the displays show
```

Quartus creates `db/`, `incremental_db/` and `output_files/` when it compiles. They are not stored
in the repo. `output_files/edge_top.sof` is the file you load onto the board.

### File types
| Extension | What it is |
|---|---|
| `.vhd` | VHDL source code (a hardware description) |
| `.qpf` | Quartus project file, the one you open |
| `.qsf` | Quartus settings file: device, source files, pin assignments |
| `.sdc` | timing constraints (clock speed) for the Timing Analyzer |
| `.sof` | compiled bitstream, loaded onto the FPGA with the Programmer (lost at power-off) |
| `.pof` | same design for the board's internal flash (kept after power-off) |
| `.rpt` / `.summary` | compile reports (resources used, timing, pins) |

## Build and program
1. Open `quartus/edge_top.qpf` in Quartus Prime Lite (18.1 or newer).
2. Processing > Start Compilation. It should end with 0 errors, and the Timing Analyzer should show no red at 50 MHz.
3. Tools > Programmer > Hardware Setup > USB-Blaster. Add `output_files/edge_top.sof`, tick Program/Configure, click Start.

## Simulate (ModelSim)
1. In ModelSim, File > Change Directory to the `sim` folder.
2. Type in the Transcript:
```
vlib work
vcom -93 ../src/edge_pkg.vhd ../src/image_selector.vhd ../src/window_extractor.vhd ../src/prewitt_unit.vhd ../src/threshold_unit.vhd ../src/edge_map_store.vhd ../src/start_finder.vhd ../src/end_finder.vhd ../src/seg7_display.vhd ../src/control_fsm.vhd ../src/edge_top.vhd tb_edge_top.vhd
vsim work.tb_edge_top
add wave -r /*
run -all
```
3. The Transcript prints one line per image, for example `IMAGE 1 : _ 2 4 7 _ 4`.

## Board controls
| Input / output | Function |
|---|---|
| SW2..SW0 | Image select (000 = `TEST_IMAGE` in `edge_pkg.vhd`) |
| KEY0 | Reset |
| KEY1 | Run again |
| LEDR0 / 1 / 2 | Done / busy / line found |
| LEDR9..7 | Image number |

Displays, left to right (HEX5 to HEX0): `_  start_row  start_col  end_row  _  end_col`.
HEX5 and HEX1 stay off because they have dead segments on our board. Dashes mean no line was found.

| SW2..SW0 | Image | Display |
|---|---|---|
| 000 | TEST_IMAGE: vertical line (3,6)-(8,6) | `_ 3 6 8 _ 6` |
| 001 | vertical line (2,4)-(7,4) | `_ 2 4 7 _ 4` |
| 010 | bottom border (9,0)-(9,9) | `_ 9 0 9 _ 9` |
| 011 | left border (0,0)-(9,0) | `_ 0 0 9 _ 0` |
| 100 | black line on white (4,1)-(4,6) | `_ 4 1 4 _ 6` |
| 101 | faint line, contrast 30 | `_ 1 7 6 _ 7` |
| 110 | 2-pixel line (5,4)-(5,5) | `_ 5 4 5 _ 5` |
| 111 | empty image | `_ - - - _ -` |
