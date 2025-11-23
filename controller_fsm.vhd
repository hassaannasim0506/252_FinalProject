library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity controller_fsm is
    port (
        clk           : in  std_logic; -- For the 1 Hz tick
        reset_n       : in  std_logic; -- hard reset
        soft_reset    : in  std_logic; -- soft Reset
        estop         : in  std_logic; -- Emergency Stop 

        req_in        : in  std_logic_vector(3 downto 0); -- Input from Request Latch
        clear_req     : out std_logic_vector(3 downto 0); -- To clear Request Latch

        current_floor : out std_logic_vector(1 downto 0); 
        door_open     : out std_logic;
        direction_up  : out std_logic; 
        direction_down: out std_logic; 
        idle_out      : out std_logic -- When elevator not moving 
    );
end entity;

architecture rtl of controller_fsm is
    
    type state_t is (
        IDLE, 
        CHECK_REQ,      -- For checking the direction 
        MOVE_UP, 
        MOVE_DOWN,
        ARRIVE,         
        DOOR_OPEN_STATE,
        DOOR_WAIT,
        DOOR_CLOSE_STATE,
        ESTOP_STATE
    );

   
    signal state_reg, state_next : state_t;

    signal floor_reg, floor_next : integer range 0 to 3;
    signal timer_reg, timer_next : integer range 0 to 5; 
    
	 
    -- Need 3, idle up down
    signal last_dir_reg, last_dir_next : integer range 0 to 2; 

    constant TRAVEL_TIME : integer := 2; -- Ticks to move one floor
    constant DOOR_TIME   : integer := 3; -- Ticks door stays open


begin

    process(state_reg, floor_reg, timer_reg, last_dir_reg, req_in, soft_reset, estop)
       
        variable v_req_here  : std_logic;
        variable v_req_above : std_logic;
        variable v_req_below : std_logic;
    begin
       
        state_next    <= state_reg;
        floor_next    <= floor_reg;
        timer_next    <= timer_reg;
        last_dir_next <= last_dir_reg;
        
		  
        clear_req      <= "0000";
        door_open      <= '0';
        direction_up   <= '0';             -- Default 
        direction_down <= '0';
        idle_out       <= '0';

        v_req_here := req_in(floor_reg);
        
        v_req_above := '0';
		  
		  
		  -- Seeing if requested floor is above or not
        if floor_reg = 0 and (req_in(3)='1' or req_in(2)='1' or req_in(1)='1') 
		  then v_req_above := '1'; 
		  end if;
		  
        if floor_reg = 1 and (req_in(3)='1' or req_in(2)='1')   -- Up cases
		  then v_req_above := '1'; 
		  end if;
		  
        if floor_reg = 2 and (req_in(3)='1') 
		  then v_req_above := '1'; 
		  end if;
		  
		  
        -- Now for Below cases 
        v_req_below := '0';
        if floor_reg = 3 and (req_in(2)='1' or req_in(1)='1' or req_in(0)='1') 
		  then v_req_below := '1'; 
		  end if;
		  
        if floor_reg = 2 and (req_in(1)='1' or req_in(0)='1') 
		  then v_req_below := '1'; 
		  end if;
		  
        if floor_reg = 1 and (req_in(0)='1') 
		  then v_req_below := '1'; 
		  end if;
		  
		  

        -- Resets logic
        if estop = '1' then
            state_next <= ESTOP_STATE;

        elsif soft_reset = '1' then -- soft resets pending quests
            state_next    <= IDLE;
            timer_next    <= 0;
            last_dir_next <= 0; 

        else            
            case state_reg is
                
                when IDLE =>
                    idle_out       <= '1';
                    last_dir_next  <= 0; -- Do not need current direction when idle
                    
                    if v_req_here = '1' then
                        state_next <= ARRIVE; 
                    elsif v_req_above = '1' or v_req_below = '1' then
                        state_next <= CHECK_REQ;
                    end if;

                
					 
                -- Direction policy following and scheduling 
                when CHECK_REQ =>
                    -- Keep going in previous dirction if request is given for sam way 
                    if last_dir_reg = 1 then -- Up
                        if v_req_above = '1' then 
                            state_next <= MOVE_UP;
                        elsif v_req_below = '1' then
                            state_next <= MOVE_DOWN;
                        else
                            state_next <= IDLE;
                        end if;
                        
                    elsif last_dir_reg = 2 then -- Down
                        if v_req_below = '1' then
                            state_next <= MOVE_DOWN;
                        elsif v_req_above = '1' then
                            state_next <= MOVE_UP;
                        else
                            state_next <= IDLE;
                        end if;
                        
                    else -- When idle and need to move consider up request first
                        if v_req_above = '1' then
                            state_next <= MOVE_UP;
                        elsif v_req_below = '1' then
                            state_next <= MOVE_DOWN;
                        else
                            state_next <= IDLE;
                        end if;
                    end if;

            
					 
                when MOVE_UP =>
                    direction_up   <= '1';
                    last_dir_next  <= 1; -- To remeber being up 
                    
                    if timer_reg >= TRAVEL_TIME - 1 then
                        floor_next <= floor_reg + 1;
                        timer_next <= 0;
                        state_next <= ARRIVE; 
                    else
                        timer_next <= timer_reg + 1;
                    end if;

                when MOVE_DOWN =>
                    direction_down <= '1';
                    last_dir_next  <= 2; -- To remember being down 
                    
                    if timer_reg >= TRAVEL_TIME - 1 then
                        floor_next <= floor_reg - 1;
                        timer_next <= 0;
                        state_next <= ARRIVE;
                    else
                        timer_next <= timer_reg + 1;
                    end if;

                
                -- Logic for arrving at floor
                when ARRIVE =>
                    if v_req_here = '1' then
                        clear_req(floor_reg) <= '1'; -- floor reached so request cleared
                        state_next           <= DOOR_OPEN_STATE;
                    else
                        state_next <= CHECK_REQ; 
                    end if;

             
                -- Logic for Door opening and closing
                when DOOR_OPEN_STATE =>
                    door_open  <= '1';
                    timer_next <= 0;
                    state_next <= DOOR_WAIT;

                when DOOR_WAIT =>
                    door_open <= '1';
                    if timer_reg >= DOOR_TIME - 1 then
                        state_next <= DOOR_CLOSE_STATE;
                        timer_next <= 0;
                    else
                        timer_next <= timer_reg + 1;
                    end if;

                when DOOR_CLOSE_STATE =>
                    state_next <= CHECK_REQ; -- Now once door closed we see where to go next
						  
						  
                -- Emergency Stop here
                when ESTOP_STATE => 
                    null;

            end case;
        end if;
    end process;

    
	 
	 
    process(clk, reset_n)
    begin
        if reset_n = '0' then  -- Aschyrnous, and active low 
            state_reg    <= IDLE;
            floor_reg    <= 0;    
            timer_reg    <= 0;    -- Hard reset everything to zero, like how it is when we turn power on
            last_dir_reg <= 0;
        elsif rising_edge(clk) then
            state_reg    <= state_next;
            floor_reg    <= floor_next;
            timer_reg    <= timer_next;
            last_dir_reg <= last_dir_next;
        end if;
    end process;

    
	 -- For Outputting 
    with floor_reg select
        current_floor <=
            "00" when 0,
            "01" when 1,
            "10" when 2,
            "11" when others;

end architecture;



