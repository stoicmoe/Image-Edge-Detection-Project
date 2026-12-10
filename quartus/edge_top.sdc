# edge_top.sdc - timing constraints for the DE10-Lite (50 MHz clock)
create_clock -name MAX10_CLK1_50 -period 20.000 [get_ports {MAX10_CLK1_50}]
derive_clock_uncertainty
# KEY and SW are asynchronous (2-FF synchronisers in edge_top); LEDs and HEX are static.
set_false_path -from [get_ports {KEY[*] SW[*]}]
set_false_path -to   [get_ports {LEDR[*] HEX0[*] HEX1[*] HEX2[*] HEX3[*] HEX4[*] HEX5[*]}]
