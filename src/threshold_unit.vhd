-- =============================================================================
-- threshold_unit.vhd  -  Adaptive threshold (peak detector)
-- Owner : Ali (thresholding)
-- Pass 1 of the FSM feeds max(|Gx|,|Gy|) of every pixel; this block keeps the
-- largest value (peak). Afterwards:
--   threshold    = peak / 2   (a right shift by one bit, no divider)
--   line_present = '1' if peak >= MIN_PEAK
-- =============================================================================
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.edge_pkg.all;

entity threshold_unit is
    port (
        clk          : in  std_logic;
        clear        : in  std_logic;   -- peak := 0
        en           : in  std_logic;   -- compare/update during pass 1
        strength     : in  mag_t;
        threshold    : out mag_t;
        line_present : out std_logic
    );
end entity threshold_unit;

architecture rtl of threshold_unit is
    signal peak : mag_t := (others => '0');
begin
    process (clk)
    begin
        if rising_edge(clk) then
            if clear = '1' then
                peak <= (others => '0');
            elsif en = '1' and strength > peak then
                peak <= strength;
            end if;
        end if;
    end process;

    threshold    <= shift_right(peak, 1);
    line_present <= '1' when peak >= MIN_PEAK else '0';
end architecture rtl;
