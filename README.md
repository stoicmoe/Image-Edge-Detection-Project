# Image Edge Detection Project

10x10 grayscale line detection with the Prewitt filter on a Terasic DE10-Lite (Intel MAX 10, 10M50DAF484C7G).
CSEN 605 / ELCT B401 Digital System Design, Winter 2026.

The start and end coordinates of the line are shown on the 7-segment display as
`start_row start_col _ _ end_row end_col`, for example `1 2 _ _ 1 8`.

## Layout
- `src/` holds the VHDL design (`edge_top` is the top level).
- `quartus/` holds the Quartus project (`edge_top.qpf`), with pin assignments and the timing file.
- `sim/` holds a GHDL testbench and its results for the 8 built-in images.

## Build and program
1. Open `quartus/edge_top.qpf` in Quartus Prime Lite.
2. Run Processing > Start Compilation.
3. Use Tools > Programmer (USB-Blaster) to load `output_files/edge_top.sof`.

## Board controls
| Input / output | Function |
|---|---|
| SW2..SW0 | Image select (000 = `TEST_IMAGE` in `edge_pkg.vhd`) |
| KEY0 | Reset |
| KEY1 | Run again |
| HEX5..HEX0 | Coordinates, or `------` when there is no line |
| LEDR0 / 1 / 2 | Done / busy / line found |

## Simulate (GHDL)
```
ghdl -a --std=08 src/edge_pkg.vhd src/image_selector.vhd src/window_extractor.vhd src/prewitt_unit.vhd \
  src/threshold_unit.vhd src/edge_map_store.vhd src/start_finder.vhd src/end_finder.vhd \
  src/seg7_display.vhd src/control_fsm.vhd src/edge_top.vhd sim/tb_edge_top.vhd
ghdl -e --std=08 tb_edge_top && ghdl -r --std=08 tb_edge_top
```
