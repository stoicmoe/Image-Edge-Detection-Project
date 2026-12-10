-- =============================================================================
-- edge_map_store.vhd  -  10x10 edge-bit memory (two maps: h and v)
-- Owner : Mahmoud
-- 200 flip-flops. clear has priority over we. Writes one pixel per clock.
-- =============================================================================
library ieee;
use ieee.std_logic_1164.all;
use work.edge_pkg.all;

entity edge_map_store is
    port (
        clk      : in  std_logic;
        clear    : in  std_logic;
        we       : in  std_logic;
        row      : in  coord_t;
        col      : in  coord_t;
        h_edge   : in  std_logic;
        v_edge   : in  std_logic;
        edge_map : out edge_map_t
    );
end entity edge_map_store;

architecture rtl of edge_map_store is
    signal map_reg : edge_map_t := EMPTY_EDGE_MAP;
begin
    process (clk)
    begin
        if rising_edge(clk) then
            if clear = '1' then
                map_reg <= EMPTY_EDGE_MAP;
            elsif we = '1' then
                map_reg.h(row, col) <= h_edge;
                map_reg.v(row, col) <= v_edge;
            end if;
        end if;
    end process;

    edge_map <= map_reg;
end architecture rtl;
