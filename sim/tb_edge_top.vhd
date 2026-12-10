library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.edge_pkg.all;
entity tb_edge_top is
  generic (FIRST : integer := 0; LAST : integer := 7);
end entity;
architecture sim of tb_edge_top is
  signal clk : std_logic := '0';
  signal KEY : std_logic_vector(1 downto 0) := "11";
  signal SW  : std_logic_vector(9 downto 0) := (others => '0');
  signal LEDR : std_logic_vector(9 downto 0);
  signal H0,H1,H2,H3,H4,H5 : std_logic_vector(7 downto 0);
  signal stop : boolean := false;
  function dec(h : std_logic_vector(7 downto 0)) return character is
  begin
    case h is
      when "11000000" => return '0'; when "11111001" => return '1';
      when "10100100" => return '2'; when "10110000" => return '3';
      when "10011001" => return '4'; when "10010010" => return '5';
      when "10000010" => return '6'; when "11111000" => return '7';
      when "10000000" => return '8'; when "10010000" => return '9';
      when "11111111" => return '_'; when "10111111" => return '-';
      when others => return '?';
    end case;
  end function;
begin
  clk <= not clk after 10 ns when not stop;
  dut : entity work.edge_top port map (clk, KEY, SW, LEDR, H0,H1,H2,H3,H4,H5);
  process
    variable s : string(1 to 6);
  begin
    KEY(0) <= '0'; wait for 100 ns; KEY(0) <= '1';
    for i in FIRST to LAST loop
      SW(2 downto 0) <= std_logic_vector(to_unsigned(i,3));
      wait for 200 ns;               -- let synchroniser see the change
      wait until LEDR(0) = '1' for 20 us;
      wait for 40 ns;
      s := dec(H5)&dec(H4)&dec(H3)&dec(H2)&dec(H1)&dec(H0);
      report "IMAGE " & integer'image(i) & " : " & s(1)&' '&s(2)&' '&s(3)&' '&s(4)&' '&s(5)&' '&s(6)
             & "  done=" & std_logic'image(LEDR(0)) & " found=" & std_logic'image(LEDR(2));
    end loop;
    stop <= true; wait;
  end process;
end architecture;
