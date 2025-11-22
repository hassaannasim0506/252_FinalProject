library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity request_latch is
    port (
        clk        : in  std_logic;
        reset_n    : in  std_logic;
        soft_reset : in  std_logic;                
        estop      : in  std_logic;

        floor_btn  : in  std_logic_vector(3 downto 0);  
        clear_req  : in  std_logic_vector(3 downto 0);

        req_out    : out std_logic_vector(3 downto 0)
    );
end entity;

architecture rtl of request_latch is

    signal req      : std_logic_vector(3 downto 0) := (others => '0');
    signal prev_btn : std_logic_vector(3 downto 0) := (others => '0');

begin

    req_out <= req;

    process(clk, reset_n, soft_reset, estop)
        variable rising : std_logic_vector(3 downto 0);
    begin
        if reset_n = '0' then                    -- hard reset
            req      <= (others => '0');
            prev_btn <= (others => '0');

        elsif estop = '1' then                   -- estop clearsrequests
            req      <= (others => '0');
            prev_btn <= (others => '0');

        elsif soft_reset = '1' then              -- soft reset clears only pending, remembers floor
            req      <= (others => '0');
            prev_btn <= floor_btn;              

        elsif rising_edge(clk) then

            -- Find rising edges
            rising := (not prev_btn) and floor_btn;

            -- Latch new rising-edge requests, clear the ones that are done
            req <= (req or rising) and (not clear_req);

            -- keep track of last state
            prev_btn <= floor_btn;
        end if;
    end process;

end architecture;

