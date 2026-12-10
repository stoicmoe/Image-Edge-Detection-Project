-- =============================================================================
-- control_fsm.vhd  -  Control unit (Moore FSM) with two passes over the image
-- Owner : Mena (integration)
--
--  S_IDLE -start-> S_CLEAR -> S_PEAK (100 clk) -> S_SCAN (100 clk) -> S_LATCH -> S_DONE
--                     ^                                                          |
--                     +--------------------- start (restart anytime) ------------+
--
--  S_CLEAR : clear edge map and peak register              (1 clock)
--  S_PEAK  : pass 1 - find the largest gradient (peak)       (100 clocks)
--  S_SCAN  : pass 2 - write edge bits with T = peak/2        (100 clocks)
--  S_LATCH : edge map complete -> capture finder outputs     (1 clock)
--  S_DONE  : hold result on the display
--  Total: 202 clocks = 4.04 us at 50 MHz.
-- =============================================================================
library ieee;
use ieee.std_logic_1164.all;
use work.edge_pkg.all;

entity control_fsm is
    port (
        clk         : in  std_logic;
        rst         : in  std_logic;    -- synchronous, active-high
        start       : in  std_logic;    -- 1-clock pulse
        row         : out coord_t;      -- pixel being processed
        col         : out coord_t;
        clear       : out std_logic;    -- clear edge map + peak
        peak_en     : out std_logic;    -- pass 1 active
        write_en    : out std_logic;    -- pass 2 active
        load_result : out std_logic;    -- capture finder outputs
        busy        : out std_logic;
        done        : out std_logic
    );
end entity control_fsm;

architecture rtl of control_fsm is

    type state_t is (S_IDLE, S_CLEAR, S_PEAK, S_SCAN, S_LATCH, S_DONE);
    signal state   : state_t := S_IDLE;
    signal row_cnt : coord_t := 0;
    signal col_cnt : coord_t := 0;

    -- '1' when the counters point at the last pixel (9,9)
    signal last_px : std_logic;

begin

    last_px <= '1' when row_cnt = IMG_SIZE - 1 and col_cnt = IMG_SIZE - 1 else '0';

    -- -------------------------------------------------------------------------
    -- State register and pixel counters
    -- -------------------------------------------------------------------------
    process (clk)
    begin
        if rising_edge(clk) then
            if rst = '1' then
                state   <= S_IDLE;
                row_cnt <= 0;
                col_cnt <= 0;

            elsif start = '1' then              -- (re)start from any state
                state   <= S_CLEAR;
                row_cnt <= 0;
                col_cnt <= 0;

            else
                -- raster counter: runs in both passes, wraps after (9,9)
                if state = S_PEAK or state = S_SCAN then
                    if col_cnt = IMG_SIZE - 1 then
                        col_cnt <= 0;
                        if row_cnt = IMG_SIZE - 1 then
                            row_cnt <= 0;
                        else
                            row_cnt <= row_cnt + 1;
                        end if;
                    else
                        col_cnt <= col_cnt + 1;
                    end if;
                end if;

                -- next-state logic
                case state is
                    when S_IDLE  => null;
                    when S_CLEAR => state <= S_PEAK;
                    when S_PEAK  => if last_px = '1' then state <= S_SCAN;  end if;
                    when S_SCAN  => if last_px = '1' then state <= S_LATCH; end if;
                    when S_LATCH => state <= S_DONE;
                    when S_DONE  => null;
                end case;
            end if;
        end if;
    end process;

    -- -------------------------------------------------------------------------
    -- Moore outputs (depend on the state only)
    -- -------------------------------------------------------------------------
    row         <= row_cnt;
    col         <= col_cnt;
    clear       <= '1' when state = S_CLEAR else '0';
    peak_en     <= '1' when state = S_PEAK  else '0';
    write_en    <= '1' when state = S_SCAN  else '0';
    load_result <= '1' when state = S_LATCH else '0';
    busy        <= '1' when state = S_CLEAR or state = S_PEAK or
                            state = S_SCAN  or state = S_LATCH else '0';
    done        <= '1' when state = S_DONE  else '0';

end architecture rtl;
