library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity tb_controller_fsm is
end entity;

architecture sim of tb_controller_fsm is
    signal clk            : std_logic := '0';
    signal reset_n        : std_logic := '0';
    signal soft_reset     : std_logic := '0';
    signal estop          : std_logic := '0';

    signal floor_btn      : std_logic_vector(3 downto 0) := (others => '0');
    signal req_wire       : std_logic_vector(3 downto 0);
    signal clear_wire     : std_logic_vector(3 downto 0);

    signal current_floor  : std_logic_vector(1 downto 0);
    signal door_open      : std_logic;
    signal direction_up   : std_logic;
    signal direction_down : std_logic;
    signal idle_out       : std_logic;

    constant CLK_PERIOD : time := 1 us;
begin
    
    clk <= not clk after CLK_PERIOD / 2;

    LATCH_INST: entity work.request_latch
        port map (
            clk        => clk,
            reset_n    => reset_n,
            soft_reset => soft_reset,
            estop      => estop,
            floor_btn  => floor_btn,
            clear_req  => clear_wire,
            req_out    => req_wire
        );

    uut: entity work.controller_fsm 
        port map (
            clk            => clk,
            reset_n        => reset_n,
            soft_reset     => soft_reset,
            estop          => estop,
            req_in         => req_wire,
            clear_req      => clear_wire,
            current_floor  => current_floor,
            door_open      => door_open,
            direction_up   => direction_up,
            direction_down => direction_down,
            idle_out       => idle_out
        );

    stim: process
    begin
        
 -- Hard Reset case
        reset_n    <= '0';
        soft_reset <= '0';
        estop      <= '0';
        floor_btn  <= "0000";
        wait for 3 * CLK_PERIOD;

        reset_n <= '1';
        wait for 3 * CLK_PERIOD;
 

        -- Moving from floor 1 to 3 
        floor_btn <= "0100";       -- request floor 3
        wait for 25 * CLK_PERIOD;
        floor_btn <= "0000";
        wait for 10 * CLK_PERIOD;
 

        -- Soft reset case
        floor_btn <= "0010";       -- request floor 2
        wait for 10 * CLK_PERIOD;

        soft_reset <= '1';
        wait for 3 * CLK_PERIOD;
        soft_reset <= '0';

        floor_btn <= "0000";
        wait for 15 * CLK_PERIOD;
 
 
 -- Emergency Stop case
        floor_btn <= "0001";       -- request floor 1
        wait for 5 * CLK_PERIOD;

        estop <= '1';
        wait for 8 * CLK_PERIOD;
        estop <= '0';
		  
		  reset_n <= '0';
        wait for 8 * CLK_PERIOD;
        reset_n <= '1';

        floor_btn <= "0000";
        wait for 20 * CLK_PERIOD;

 -- Checking direction policy followed
        floor_btn <= "1000";       -- request floor 4
        wait for 25 * CLK_PERIOD;
        floor_btn <= "0000";
        wait for 10 * CLK_PERIOD;

        -- request floor 2
        floor_btn <= "0010";
        wait for 15 * CLK_PERIOD;

        -- request floor 3
        floor_btn <= "0100";
        wait for 25 * CLK_PERIOD;

        floor_btn <= "0000";
        wait for 20 * CLK_PERIOD;
 
        -- Requestin when door open
        floor_btn <= "0010";  -- request floor 2
        wait for 20 * CLK_PERIOD; 

        floor_btn <= "1000";  -- new request while door is open here 
        wait for 10 * CLK_PERIOD;

        floor_btn <= "0000";
        wait for 40 * CLK_PERIOD;

        wait;
    end process;
end architecture;
