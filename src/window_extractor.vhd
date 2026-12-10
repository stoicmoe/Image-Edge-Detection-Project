-- =============================================================================
-- window_extractor.vhd  -  3x3 neighbourhood of pixel (row, col)
-- Owner : Mahmoud
-- Boundary handling: REPLICATE padding. A neighbour outside the image takes
-- the value of the nearest border pixel, so a flat background never creates
-- false edges at the image border (zero padding would, on white images).
-- Purely combinational.
-- =============================================================================
library ieee;
use ieee.std_logic_1164.all;
use work.edge_pkg.all;

entity window_extractor is
    port (
        image  : in  image_t;
        row    : in  coord_t;
        col    : in  coord_t;
        window : out window_t
    );
end entity window_extractor;

architecture rtl of window_extractor is

    function clamp(i : integer) return coord_t is
    begin
        if i < 0 then
            return 0;
        elsif i > IMG_SIZE - 1 then
            return IMG_SIZE - 1;
        else
            return i;
        end if;
    end function;

begin
    process (image, row, col)
    begin
        for dr in 0 to 2 loop
            for dc in 0 to 2 loop
                window(dr, dc) <= image(clamp(row + dr - 1), clamp(col + dc - 1));
            end loop;
        end loop;
    end process;
end architecture rtl;
