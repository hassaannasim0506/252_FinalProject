library ieee;
use ieee.std_logic_1164.all;

entity elevator_top is
    port (
        CLOCK_50 : in  std_logic;                   
        KEY      : in  std_logic_vector(2 downto 0); -- Use for resets
        SW       : in  std_logic_vector(3 downto 0); -- For floor requests 

        HEX0     : out std_logic_vector(6 downto 0); 
        LEDR     : out std_logic_vector(4 downto 0)  
    );
end entity;

architecture structural of elevator_top is

    signal tick_1hz      : std_logic;

    signal req_s         : std_logic_vector(3 downto 0);
    signal clear_req_s   : std_logic_vector(3 downto 0);

    signal floor_s       : std_logic_vector(1 downto 0);
    signal door_s        : std_logic;
    signal up_s          : std_logic;

    signal down_s        : std_logic;
    signal idle_s        : std_logic;

    signal estop_active  : std_logic;
    signal soft_reset_active : std_logic;

begin

    estop_active      <= not KEY(1);   -- Emergency stop active low
    soft_reset_active <= not KEY(2);   -- Soft reset active low

    CLKDIV: entity work.clk_div  -- Port map to clk.div
        port map (
            clk       => CLOCK_50,
            reset_n   => KEY(0),      
            tick_1hz  => tick_1hz
        );

    REQLATCH: entity work.request_latch -- Port map to request.latch
        port map (
            clk        => tick_1hz,
            reset_n    => KEY(0),
            soft_reset => soft_reset_active,
            estop      => estop_active,
            floor_btn  => SW,
            clear_req  => clear_req_s,
            req_out    => req_s
        );

    CTRL: entity work.controller_fsm  -- Port map to controller_fsm
        port map (
            clk           => tick_1hz,
            reset_n       => KEY(0),
            soft_reset    => soft_reset_active,
            estop         => estop_active,

            req_in        => req_s,
            clear_req     => clear_req_s,

            current_floor => floor_s,
            door_open     => door_s,
            direction_up  => up_s,
            direction_down=> down_s,
            idle_out      => idle_s
        );

    DISP: entity work.display_driver  -- Port map to display_driver
        port map (
            current_floor => floor_s,
            door_open     => door_s,
            direction_up  => up_s,
            direction_down=> down_s,
            idle_out      => idle_s,
            estop         => estop_active,

            HEX0          => HEX0,
            LEDR          => LEDR
        );

end architecture;
