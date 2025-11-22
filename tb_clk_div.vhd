library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity tb_clk_div is
end entity;

architecture sim of tb_clk_div is
    signal clk      : std_logic := '0';
    signal reset_n  : std_logic := '0';
    signal tick_1hz : std_logic;

    constant CLK_PERIOD : time := 1 us; 
begin
   
    clk <= not clk after CLK_PERIOD / 2;

    uut: entity work.clk_div
        port map (
            clk      => clk,
            reset_n  => reset_n,
            tick_1hz => tick_1hz
        );

    stim: process
    begin
        -- Hard Reset
        
        reset_n <= '0';
        wait for 5 * CLK_PERIOD;

        -- Let go of Reset

        reset_n <= '1';

       
        wait for 500 * CLK_PERIOD; -- Do not want to wait whole time 

        wait;
    end process;

end architecture;
