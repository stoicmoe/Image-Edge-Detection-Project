-- =============================================================================
-- edge_top.vhd  -  Top-level entity for the Terasic DE10-Lite
-- Owner : Mena (integration)
--
-- Board I/O
--   MAX10_CLK1_50 : 50 MHz clock
--   KEY(0)        : reset              (push button, active-low)
--   KEY(1)        : run again          (push button, active-low)
--   SW(2..0)      : image select, 000 = TEST_IMAGE (changing it re-runs)
--   HEX5..HEX0    : _ start_row start_col end_row _ end_col  ("_ - - - _ -" = no line)
--   LEDR(0) done | LEDR(1) busy | LEDR(2) line found | LEDR(9..7) image no.
--
-- Data path
--   image_selector -> window_extractor -> prewitt_unit -+-> threshold_unit (pass 1)
--                                                       +-> edge_map_store (pass 2)
--   edge_map_store -> start_finder / end_finder -> result registers -> seg7_display
--   control_fsm sequences everything.
-- =============================================================================
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.edge_pkg.all;

entity edge_top is
    port (
        MAX10_CLK1_50 : in  std_logic;
        KEY           : in  std_logic_vector(1 downto 0);
        SW            : in  std_logic_vector(9 downto 0);
        LEDR          : out std_logic_vector(9 downto 0);
        HEX0          : out std_logic_vector(7 downto 0);
        HEX1          : out std_logic_vector(7 downto 0);
        HEX2          : out std_logic_vector(7 downto 0);
        HEX3          : out std_logic_vector(7 downto 0);
        HEX4          : out std_logic_vector(7 downto 0);
        HEX5          : out std_logic_vector(7 downto 0)
    );
end entity edge_top;

architecture structural of edge_top is

    -- clock, reset, synchronised inputs, start logic
    signal clk        : std_logic;
    signal rst        : std_logic;
    signal key_meta   : std_logic_vector(1 downto 0) := (others => '1');
    signal key_sync   : std_logic_vector(1 downto 0) := (others => '1');
    signal key1_prev  : std_logic := '1';
    signal sw_meta    : std_logic_vector(SEL_WIDTH - 1 downto 0) := (others => '0');
    signal sw_sync    : std_logic_vector(SEL_WIDTH - 1 downto 0) := (others => '0');
    signal sw_prev    : std_logic_vector(SEL_WIDTH - 1 downto 0) := (others => '0');
    signal sel_active : std_logic_vector(SEL_WIDTH - 1 downto 0) := (others => '0');
    signal first_run  : std_logic := '1';
    signal start_req  : std_logic := '0';

    -- control
    signal row, col     : coord_t;
    signal clear        : std_logic;
    signal peak_en      : std_logic;
    signal write_en     : std_logic;
    signal load_result  : std_logic;
    signal busy, done   : std_logic;

    -- data path
    signal image        : image_t;
    signal window       : window_t;
    signal gx, gy       : grad_t;
    signal magnitude    : mag_t;
    signal strength     : mag_t;
    signal threshold    : mag_t;
    signal line_present : std_logic;
    signal h_edge       : std_logic;
    signal v_edge       : std_logic;
    signal edge_map     : edge_map_t;

    -- finder outputs
    signal start_row, start_col : coord_t;
    signal end_row,   end_col   : coord_t;
    signal start_found          : std_logic;
    signal end_found            : std_logic;

    -- latched result
    signal res_start_row, res_start_col : coord_t   := 0;
    signal res_end_row,   res_end_col   : coord_t   := 0;
    signal res_valid                    : std_logic := '0';

begin

    clk <= MAX10_CLK1_50;

    -- =========================================================================
    -- 1) Two-flip-flop synchronisers for the asynchronous board inputs
    -- =========================================================================
    process (clk)
    begin
        if rising_edge(clk) then
            key_meta <= KEY;
            key_sync <= key_meta;
            sw_meta  <= SW(SEL_WIDTH - 1 downto 0);
            sw_sync  <= sw_meta;
        end if;
    end process;

    rst <= not key_sync(0);                        -- KEY0 is active-low

    -- =========================================================================
    -- 2) Start request: after reset, on KEY1 press, or when the switches change
    -- =========================================================================
    process (clk)
    begin
        if rising_edge(clk) then
            key1_prev <= key_sync(1);
            if rst = '1' then
                first_run  <= '1';
                start_req  <= '0';
                sw_prev    <= sw_sync;
                sel_active <= sw_sync;
            else
                start_req <= '0';
                sw_prev   <= sw_sync;
                if first_run = '1'
                   or sw_sync /= sw_prev
                   or (key1_prev = '1' and key_sync(1) = '0') then
                    start_req  <= '1';
                    sel_active <= sw_sync;          -- freeze image for this run
                    first_run  <= '0';
                end if;
            end if;
        end if;
    end process;

    -- =========================================================================
    -- 3) Module instances
    -- =========================================================================
    u_fsm : entity work.control_fsm
        port map (
            clk => clk, rst => rst, start => start_req,
            row => row, col => col,
            clear => clear, peak_en => peak_en, write_en => write_en,
            load_result => load_result, busy => busy, done => done
        );

    u_selector : entity work.image_selector
        port map (sel => sel_active, image => image);

    u_window : entity work.window_extractor
        port map (image => image, row => row, col => col, window => window);

    u_prewitt : entity work.prewitt_unit
        port map (
            window => window, threshold => threshold,
            gx => gx, gy => gy, magnitude => magnitude, strength => strength,
            h_edge => h_edge, v_edge => v_edge
        );

    u_threshold : entity work.threshold_unit
        port map (
            clk => clk, clear => clear, en => peak_en, strength => strength,
            threshold => threshold, line_present => line_present
        );

    u_edge_map : entity work.edge_map_store
        port map (
            clk => clk, clear => clear, we => write_en,
            row => row, col => col, h_edge => h_edge, v_edge => v_edge,
            edge_map => edge_map
        );

    u_start : entity work.start_finder
        port map (edge_map => edge_map, start_row => start_row,
                  start_col => start_col, found => start_found);

    u_end : entity work.end_finder
        port map (edge_map => edge_map, end_row => end_row,
                  end_col => end_col, found => end_found);

    -- =========================================================================
    -- 4) Result registers (loaded once, when the edge map is complete)
    -- =========================================================================
    process (clk)
    begin
        if rising_edge(clk) then
            if rst = '1' then
                res_start_row <= 0;  res_start_col <= 0;
                res_end_row   <= 0;  res_end_col   <= 0;
                res_valid     <= '0';
            elsif load_result = '1' then
                res_start_row <= start_row;
                res_start_col <= start_col;
                res_end_row   <= end_row;
                res_end_col   <= end_col;
                res_valid     <= start_found and end_found and line_present;
            end if;
        end if;
    end process;

    -- =========================================================================
    -- 5) Display and LEDs
    -- =========================================================================
    u_display : entity work.seg7_display
        port map (
            start_row => res_start_row, start_col => res_start_col,
            end_row   => res_end_row,   end_col   => res_end_col,
            show => done, valid => res_valid,
            hex5 => HEX5, hex4 => HEX4, hex3 => HEX3,
            hex2 => HEX2, hex1 => HEX1, hex0 => HEX0
        );

    LEDR(0)          <= done;
    LEDR(1)          <= busy;
    LEDR(2)          <= res_valid and done;
    LEDR(6 downto 3) <= (others => '0');
    LEDR(9 downto 7) <= sel_active;

end architecture structural;
