library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity display_driver is
    port (
        current_floor : in  std_logic_vector(1 downto 0);
        door_open     : in  std_logic;
        direction_up        : in  std_logic;
        direction_down      : in  std_logic;
        idle_out      : in  std_logic;
        estop         : in  std_logic;

        HEX0 : out std_logic_vector(6 downto 0);
        LEDR : out std_logic_vector(4 downto 0)  -- Need 1 LED for each elevator movement
    );
end entity;

architecture rtl of display_driver is
begin

    process(current_floor)
    begin
        case to_integer(unsigned(current_floor)) is
            when 0 => HEX0 <= "1111001"; -- For 1 
            when 1 => HEX0 <= "0100100"; -- For 2
            when 2 => HEX0 <= "0110000"; -- For 3 
            when others => HEX0 <= "0011001"; -- For 4 
        end case;
    end process;

    LEDR(0) <= door_open;
    LEDR(1) <= direction_up;
    LEDR(2) <= direction_down;  -- Connecting LEDs to elevator movement
    LEDR(3) <= idle_out;
    LEDR(4) <= estop;

end architecture;
