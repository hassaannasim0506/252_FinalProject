library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity clk_div is
    port (
        clk       : in  std_logic;     -- 50 MHz
        reset_n   : in  std_logic;     -- active-low reset
        tick_1hz  : out std_logic      -- Will be turning 50MHZ into 1Hz (1sec is good for project)
    );
end entity;

architecture rtl of clk_div is
    signal count : unsigned(25 downto 0) := (others => '0');
    signal tick  : std_logic := '0';
begin

    tick_1hz <= tick;

    process(clk, reset_n)
    begin
        if reset_n = '0' then
            tick  <= '0';
            count <= (others => '0');

        elsif rising_edge(clk) then
            if count = 49999999 then
                count <= (others => '0');
                tick  <= '1';
            else
                count <= count + 1;
                tick  <= '0';
            end if;
        end if;
    end process;

end architecture;
