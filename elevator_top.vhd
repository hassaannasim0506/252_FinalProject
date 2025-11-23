library ieee;
use ieee.std_logic_1164.all;

entity elevator_top is
    port (
        CLOCK_50 : in  std_logic;
        KEY      : in  std_logic_vector(2 downto 0);
        SW       : in  std_logic_vector(3 downto 0);

        HEX0     : out std_logic_vector(6 downto 0);
        LEDR     : out std_logic_vector(4 downto 0)
    );
end entity;

architecture structural of elevator_top is

    signal tick_1hz : std_logic;

    signal req_s        : std_logic_vector(3 downto 0);
    signal clear_req_s  : std_logic_vector(3 downto 0);

    signal floor_s : std_logic_vector(1 downto 0);

begin

    CLKDIV: entity work.clk_div
        port map (
            clk       => CLOCK_50,
            reset_n   => KEY(0),
            tick_1hz  => tick_1hz
        );

    REQLATCH: entity work.request_latch
        port map (
            clk        => tick_1hz,
            reset_n    => KEY(0),
            soft_reset => '0',         -- TODO: connect later
            estop      => '0',         -- TODO: connect later
            floor_btn  => SW,
            clear_req  => clear_req_s,
            req_out    => req_s
        );

    -- Display not wired yet
    HEX0 <= (others => '1');
    LEDR <= (others => '0');

end architecture;
