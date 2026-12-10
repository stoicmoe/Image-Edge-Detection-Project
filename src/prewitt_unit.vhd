-- =============================================================================
-- prewitt_unit.vhd  -  Prewitt gradients for one 3x3 window
-- Owner : Ali
--
--        Gx kernel            Gy kernel
--       -1   0  +1           -1  -1  -1
--       -1   0  +1            0   0   0
--       -1   0  +1           +1  +1  +1
--
--   Gx = right column - left column   (strong next to a VERTICAL line)
--   Gy = bottom row   - top row       (strong next to a HORIZONTAL line)
-- Kernel weights are only -1/0/+1, so no multipliers: adders only.
-- Purely combinational.
-- =============================================================================
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.edge_pkg.all;

entity prewitt_unit is
    port (
        window    : in  window_t;
        threshold : in  mag_t;      -- from threshold_unit (peak / 2)
        gx        : out grad_t;
        gy        : out grad_t;
        magnitude : out mag_t;      -- |Gx| + |Gy|   (for reporting)
        strength  : out mag_t;      -- max(|Gx|,|Gy|) (for peak search)
        h_edge    : out std_logic;  -- |Gy| > threshold
        v_edge    : out std_logic   -- |Gx| > threshold
    );
end entity prewitt_unit;

architecture rtl of prewitt_unit is

    -- 8-bit pixel -> 11-bit signed (zero-extended, so always positive)
    function px(p : pixel_t) return grad_t is
    begin
        return signed(resize(p, grad_t'length));
    end function;

begin
    process (window, threshold)
        variable left_s, right_s, top_s, bottom_s : grad_t;
        variable vx, vy : grad_t;
        variable ax, ay : mag_t;
    begin
        left_s   := px(window(0, 0)) + px(window(1, 0)) + px(window(2, 0));
        right_s  := px(window(0, 2)) + px(window(1, 2)) + px(window(2, 2));
        top_s    := px(window(0, 0)) + px(window(0, 1)) + px(window(0, 2));
        bottom_s := px(window(2, 0)) + px(window(2, 1)) + px(window(2, 2));

        vx := right_s  - left_s;
        vy := bottom_s - top_s;
        ax := unsigned(abs(vx));
        ay := unsigned(abs(vy));

        gx        <= vx;
        gy        <= vy;
        magnitude <= ax + ay;

        if ax > ay then
            strength <= ax;
        else
            strength <= ay;
        end if;

        if ay > threshold then h_edge <= '1'; else h_edge <= '0'; end if;
        if ax > threshold then v_edge <= '1'; else v_edge <= '0'; end if;
    end process;
end architecture rtl;
