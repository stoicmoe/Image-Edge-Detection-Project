-- =============================================================================
-- edge_pkg.vhd  -  Shared package (types, constants, THE TEST IMAGE)
-- Project : 10x10 Prewitt edge detection on the DE10-Lite (MAX 10)
-- Course  : CSEN 605 / ELCT B401 Digital System Design, Winter 2026
-- Owner   : Mena (integration)
-- =============================================================================
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

package edge_pkg is

    -- -------------------------------------------------------------------------
    -- Geometry
    -- -------------------------------------------------------------------------
    constant IMG_SIZE : integer := 10;
    subtype  coord_t  is integer range 0 to IMG_SIZE - 1;   -- 0..9 (4 bits)

    -- -------------------------------------------------------------------------
    -- Pixel / image / window
    -- -------------------------------------------------------------------------
    subtype pixel_t  is unsigned(7 downto 0);                -- 0 black .. 255 white
    type    image_t  is array (0 to IMG_SIZE - 1, 0 to IMG_SIZE - 1) of pixel_t;
    type    window_t is array (0 to 2, 0 to 2) of pixel_t;   -- (1,1) = centre

    -- Same image written as plain integers (easy to type by hand)
    subtype gray_t      is integer range 0 to 255;
    type    int_image_t is array (0 to IMG_SIZE - 1, 0 to IMG_SIZE - 1) of gray_t;

    -- =========================================================================
    -- >>> THE IMAGE UNDER TEST (shown when SW2..SW0 = 000) <<<
    -- Edit these 100 numbers to test any image, then recompile.
    -- Rows top to bottom = row 0..9, columns left to right = col 0..9.
    -- Now: a vertical line from (3,6) to (8,6).
    -- Expected display: _ 3 6 8 _ 6
    -- (The original PDF example was a line from (1,2) to (1,8).)
    -- =========================================================================
    constant TEST_IMAGE : int_image_t := (
        --  c0   c1   c2   c3   c4   c5   c6   c7   c8   c9
        (    0,   0,   0,   0,   0,   0,   0,   0,   0,   0 ),   -- r0
        (    0,   0,   0,   0,   0,   0,   0,   0,   0,   0 ),   -- r1
        (    0,   0,   0,   0,   0,   0,   0,   0,   0,   0 ),   -- r2
        (    0,   0,   0,   0,   0,   0, 255,   0,   0,   0 ),   -- r3
        (    0,   0,   0,   0,   0,   0, 255,   0,   0,   0 ),   -- r4
        (    0,   0,   0,   0,   0,   0, 255,   0,   0,   0 ),   -- r5
        (    0,   0,   0,   0,   0,   0, 255,   0,   0,   0 ),   -- r6
        (    0,   0,   0,   0,   0,   0, 255,   0,   0,   0 ),   -- r7
        (    0,   0,   0,   0,   0,   0, 255,   0,   0,   0 ),   -- r8
        (    0,   0,   0,   0,   0,   0,   0,   0,   0,   0 )    -- r9
    );

    -- -------------------------------------------------------------------------
    -- Prewitt results
    -- -------------------------------------------------------------------------
    subtype grad_t is signed(10 downto 0);      -- Gx, Gy : -765 .. +765
    subtype mag_t  is unsigned(10 downto 0);    -- |G| values : 0 .. 1530

    -- Adaptive threshold: T = peak / 2, where peak = largest |Gx| or |Gy| in
    -- the image. An edge needs |G| > T.
    --   full line response (3 px) = peak      -> accepted
    --   line end          (2 px) = 2/3 peak   -> accepted
    --   spill past end    (1 px) = 1/3 peak   -> rejected
    -- Works for any contrast and for dark-on-light lines.
    -- If peak < MIN_PEAK there is no real line (blank / almost flat image).
    constant MIN_PEAK : integer := 60;          -- = 2 px x contrast 30

    -- -------------------------------------------------------------------------
    -- Edge map: one bit per pixel, two maps
    --   h : |Gy| > T  (edges of a HORIZONTAL line)
    --   v : |Gx| > T  (edges of a VERTICAL line)
    -- -------------------------------------------------------------------------
    type bit_map_t  is array (0 to IMG_SIZE - 1, 0 to IMG_SIZE - 1) of std_logic;
    type edge_map_t is record
        h : bit_map_t;
        v : bit_map_t;
    end record;

    constant EMPTY_BIT_MAP  : bit_map_t  := (others => (others => '0'));
    constant EMPTY_EDGE_MAP : edge_map_t := (h => EMPTY_BIT_MAP, v => EMPTY_BIT_MAP);

    -- -------------------------------------------------------------------------
    -- Image selector
    -- -------------------------------------------------------------------------
    constant SEL_WIDTH  : integer := 3;               -- SW2..SW0
    constant NUM_IMAGES : integer := 2 ** SEL_WIDTH;  -- 8 images

end package edge_pkg;
