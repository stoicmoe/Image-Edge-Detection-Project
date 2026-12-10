-- =============================================================================
-- image_selector.vhd  -  Image ROM, selected by SW2..SW0
-- Owner : Selim
--   000 -> TEST_IMAGE from edge_pkg (the image under test)
--   001..111 -> built-in demo images
-- Purely combinational: an 8-to-1 multiplexer per pixel bit.
-- =============================================================================
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.edge_pkg.all;

entity image_selector is
    port (
        sel   : in  std_logic_vector(SEL_WIDTH - 1 downto 0);
        image : out image_t
    );
end entity image_selector;

architecture rtl of image_selector is

    -- integer image -> pixel image (evaluated at compile time)
    function to_image(g : int_image_t) return image_t is
        variable img : image_t;
    begin
        for r in 0 to IMG_SIZE - 1 loop
            for c in 0 to IMG_SIZE - 1 loop
                img(r, c) := to_unsigned(g(r, c), 8);
            end loop;
        end loop;
        return img;
    end function;

    -- rectangle (r0..r1, c0..c1) in colour fg on background bg (compile time)
    function make_line(r0, c0, r1, c1 : integer; fg, bg : gray_t) return image_t is
        variable img : image_t;
    begin
        for r in 0 to IMG_SIZE - 1 loop
            for c in 0 to IMG_SIZE - 1 loop
                if r >= r0 and r <= r1 and c >= c0 and c <= c1 then
                    img(r, c) := to_unsigned(fg, 8);
                else
                    img(r, c) := to_unsigned(bg, 8);
                end if;
            end loop;
        end loop;
        return img;
    end function;

    type rom_t is array (0 to NUM_IMAGES - 1) of image_t;
    constant ROM : rom_t := (
        0 => to_image(TEST_IMAGE),               -- image under test
        1 => make_line(2, 4, 7, 4, 255,   0),    -- vertical        (2,4)-(7,4)
        2 => make_line(9, 0, 9, 9, 255,   0),    -- bottom border   (9,0)-(9,9)
        3 => make_line(0, 0, 9, 0, 255,   0),    -- left border     (0,0)-(9,0)
        4 => make_line(4, 1, 4, 6,   0, 255),    -- black on white  (4,1)-(4,6)
        5 => make_line(1, 7, 6, 7, 130, 100),    -- faint line, contrast 30
        6 => make_line(5, 4, 5, 5, 255,   0),    -- 2-pixel line    (5,4)-(5,5)
        7 => make_line(0, 0, 0, 0,   0,   0)     -- empty -> "------"
    );

begin
    image <= ROM(to_integer(unsigned(sel)));
end architecture rtl;
