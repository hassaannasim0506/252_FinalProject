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

    -- Placeholder signals only
    signal tick_1hz : std_logic;
    signal req_s    : std_logic_vector(3 downto 0);
    signal floor_s  : std_logic_vector(1 downto 0);

begin

    -- Temporary stub outputs
    HEX0 <= (others => '1');
    LEDR <= (others => '0');

    -- No component instantiations yet

end architecture;
