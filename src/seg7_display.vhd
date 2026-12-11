-- =============================================================================
-- seg7_display.vhd  -  Coordinates to the six DE10-Lite 7-segment digits
-- Owner : Selim
-- DE10-Lite: every digit has its own 8 pins (NO multiplexing), ACTIVE-LOW.
-- Bit order: hexN(0)=a (1)=b (2)=c (3)=d (4)=e (5)=f (6)=g (7)=DP
--
--      HEX5  HEX4  HEX3  HEX2  HEX1  HEX0
--       _     sr    sc    er    _     ec         e.g.  _ 1 2 1 _ 8
-- HEX5 and HEX1 are always blank: on our board HEX5 has a dead middle
-- segment and HEX1 a dead bottom segment.
-- Purely combinational.
-- =============================================================================
library ieee;
use ieee.std_logic_1164.all;
use work.edge_pkg.all;

entity seg7_display is
    port (
        start_row : in  coord_t;
        start_col : in  coord_t;
        end_row   : in  coord_t;
        end_col   : in  coord_t;
        show      : in  std_logic;   -- '0' -> all digits off (processing)
        valid     : in  std_logic;   -- '0' -> "------"     (no line found)
        hex5, hex4, hex3, hex2, hex1, hex0 : out std_logic_vector(7 downto 0)
    );
end entity seg7_display;

architecture rtl of seg7_display is

    constant SEG_BLANK : std_logic_vector(7 downto 0) := "11111111";
    constant SEG_DASH  : std_logic_vector(7 downto 0) := "10111111";  -- g only

    function digit(d : coord_t) return std_logic_vector is
    begin                                   --  DP g f e d c b a
        case d is
            when 0      => return "11000000";
            when 1      => return "11111001";
            when 2      => return "10100100";
            when 3      => return "10110000";
            when 4      => return "10011001";
            when 5      => return "10010010";
            when 6      => return "10000010";
            when 7      => return "11111000";
            when 8      => return "10000000";
            when others => return "10010000";   -- 9
        end case;
    end function;

begin
    process (start_row, start_col, end_row, end_col, show, valid)
    begin
        if show = '0' then
            hex5 <= SEG_BLANK;  hex4 <= SEG_BLANK;  hex3 <= SEG_BLANK;
            hex2 <= SEG_BLANK;  hex1 <= SEG_BLANK;  hex0 <= SEG_BLANK;
        elsif valid = '0' then
            hex5 <= SEG_BLANK;  hex4 <= SEG_DASH;   hex3 <= SEG_DASH;
            hex2 <= SEG_DASH;   hex1 <= SEG_BLANK;  hex0 <= SEG_DASH;
        else
            hex5 <= SEG_BLANK;
            hex4 <= digit(start_row);
            hex3 <= digit(start_col);
            hex2 <= digit(end_row);
            hex1 <= SEG_BLANK;
            hex0 <= digit(end_col);
        end if;
    end process;
end architecture rtl;
