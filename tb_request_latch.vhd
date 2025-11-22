library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity tb_request_latch is
end entity;

architecture sim of tb_request_latch is
    signal clk        : std_logic := '0';
    signal reset_n    : std_logic := '0';
    signal soft_reset : std_logic := '0';
    signal estop      : std_logic := '0';

    signal floor_btn  : std_logic_vector(3 downto 0) := (others => '0');
    signal clear_req  : std_logic_vector(3 downto 0) := (others => '0');
    signal req_out    : std_logic_vector(3 downto 0);

    constant CLK_PERIOD : time := 1 us;
begin

    clk <= not clk after CLK_PERIOD / 2;

    uut: entity work.request_latch
        port map (
            clk        => clk,
            reset_n    => reset_n,
            soft_reset => soft_reset,
            estop      => estop,
            floor_btn  => floor_btn,
            clear_req  => clear_req,
            req_out    => req_out
        );

    stim: process
    begin
        
        reset_n    <= '0';
        soft_reset <= '0';
        estop      <= '0';
        floor_btn  <= "0000";
        clear_req  <= "0000";
        
        wait for 2 * CLK_PERIOD;
        
        reset_n <= '1'; -- Release reset so it starts working
        wait for 2 * CLK_PERIOD;
        
        floor_btn <= "0001"; -- floor 1
        wait for CLK_PERIOD;
        floor_btn <= "0000";
        wait for 2 * CLK_PERIOD;

        floor_btn <= "1100";   -- floor 3 and 4
        wait for CLK_PERIOD;
        floor_btn <= "0000";
        wait for 2 * CLK_PERIOD;

        -- Clear floor 3 request only here
        clear_req <= "0100";   
        wait for CLK_PERIOD;
        clear_req <= "0000";
        wait for CLK_PERIOD;

        -- Soft reset(to clear all pending requests)
        soft_reset <= '1';
        wait for CLK_PERIOD;
        soft_reset <= '0';
        wait for 2 * CLK_PERIOD;
      
        -- Hard Reset
        floor_btn <= "0010";   -- floor 2
        wait for CLK_PERIOD;
        floor_btn <= "0000";
        wait for 2 * CLK_PERIOD;

        floor_btn <= "1000";  -- floor 4
        wait for CLK_PERIOD;
        floor_btn <= "0000";
        wait for 2 * CLK_PERIOD;

        reset_n <= '0';    
        wait for 2 * CLK_PERIOD;        -- Hard resetting here
        reset_n <= '1';
        wait for 2 * CLK_PERIOD;

        -- Emergency Stop
        floor_btn <= "0001";   -- floor 1
        wait for CLK_PERIOD;
        floor_btn <= "0000";
        wait for 2 * CLK_PERIOD;

        estop <= '1';                      
        wait for CLK_PERIOD;            -- Emergency stopping here
        estop <= '0';
        wait for 2 * CLK_PERIOD;

        wait;
    end process;
end architecture;