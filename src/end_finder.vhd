-- =============================================================================
-- end_finder.vhd  -  End coordinate of the line from the edge map
-- Owner : Lojain
-- Same method as start_finder; End = LAST edge position along the line.
-- Special cases handled: no line (found = '0'), line on the image border.
-- Purely combinational.
-- =============================================================================
library ieee;
use ieee.std_logic_1164.all;
use work.edge_pkg.all;

entity end_finder is
    port (
        edge_map : in  edge_map_t;
        end_row  : out coord_t;
        end_col  : out coord_t;
        found    : out std_logic
    );
end entity end_finder;

architecture rtl of end_finder is

    subtype flags_t is std_logic_vector(0 to IMG_SIZE - 1);

    function first_one(f : flags_t) return coord_t is
    begin
        for i in 0 to IMG_SIZE - 1 loop
            if f(i) = '1' then return i; end if;
        end loop;
        return 0;
    end function;

    function last_one(f : flags_t) return coord_t is
    begin
        for i in IMG_SIZE - 1 downto 0 loop
            if f(i) = '1' then return i; end if;
        end loop;
        return 0;
    end function;

    function band_centre(f : flags_t) return coord_t is
        variable a, b : coord_t;
    begin
        a := first_one(f);
        b := last_one(f);
        if b - a = 1 and a = 0 then
            return 0;
        elsif b - a = 1 and b = IMG_SIZE - 1 then
            return IMG_SIZE - 1;
        else
            return (a + b) / 2;
        end if;
    end function;

begin
    process (edge_map)
        variable cnt_h, cnt_v : integer range 0 to IMG_SIZE * IMG_SIZE;
        variable row_h, col_h : flags_t;
        variable row_v, col_v : flags_t;
    begin
        cnt_h := 0;
        cnt_v := 0;
        row_h := (others => '0');  col_h := (others => '0');
        row_v := (others => '0');  col_v := (others => '0');

        for r in 0 to IMG_SIZE - 1 loop
            for c in 0 to IMG_SIZE - 1 loop
                if edge_map.h(r, c) = '1' then
                    cnt_h := cnt_h + 1;
                    row_h(r) := '1';
                    col_h(c) := '1';
                end if;
                if edge_map.v(r, c) = '1' then
                    cnt_v := cnt_v + 1;
                    row_v(r) := '1';
                    col_v(c) := '1';
                end if;
            end loop;
        end loop;

        if cnt_h = 0 and cnt_v = 0 then
            found   <= '0';
            end_row <= 0;
            end_col <= 0;
        elsif cnt_h >= cnt_v then                   -- horizontal line
            found   <= '1';
            end_row <= band_centre(row_h);
            end_col <= last_one(col_h);
        else                                        -- vertical line
            found   <= '1';
            end_row <= last_one(row_v);
            end_col <= band_centre(col_v);
        end if;
    end process;
end architecture rtl;
