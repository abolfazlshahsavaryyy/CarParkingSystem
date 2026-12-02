
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity parking_controller is

    port (
        clk          : in  STD_LOGIC;
        reset_n      : in  STD_LOGIC;

        front_sensor : in  STD_LOGIC;
        back_sensor  : in  STD_LOGIC;

        password     : in  STD_LOGIC_VECTOR(1 downto 0);

        GREEN_LED    : out STD_LOGIC;
        RED_LED      : out STD_LOGIC;

        HEX_1        : out STD_LOGIC_VECTOR(6 downto 0);
        HEX_2        : out STD_LOGIC_VECTOR(6 downto 0)
    );

end parking_controller;


architecture Behavioral of parking_controller is

    -- Five FSM states
    type state_type is (
        IDLE,
        WAIT_PASSWORD,
        WRONG_PASS,
        RIGHT_PASS,
        STOP
    );

    signal current_state : state_type := IDLE;
    signal next_state    : state_type := IDLE;

    -- Four-cycle waiting counter
    signal counter_wait : INTEGER range 0 to 3 := 0;

    -- LED blinking signal
    signal blink : STD_LOGIC := '0';

    -- Seven-segment display decoder
    -- Active-low, segment order: abcdefg

    function seven_segment(
        value : STD_LOGIC_VECTOR(3 downto 0)
    ) return STD_LOGIC_VECTOR is

        variable segments : STD_LOGIC_VECTOR(6 downto 0);

    begin

        case value is

            when "0000" => segments := "0000001"; -- 0
            when "0001" => segments := "1001111"; -- 1
            when "0010" => segments := "0010010"; -- 2
            when "0011" => segments := "0000110"; -- 3
            when "0100" => segments := "1001100"; -- 4
            when "0101" => segments := "0100100"; -- 5
            when "0110" => segments := "0100000"; -- 6
            when "0111" => segments := "0001111"; -- 7
            when "1000" => segments := "0000000"; -- 8
            when "1001" => segments := "0000100"; -- 9

            when "1010" => segments := "0001000"; -- A
            when "1011" => segments := "1100000"; -- b
            when "1100" => segments := "0110001"; -- C
            when "1101" => segments := "1000010"; -- d
            when "1110" => segments := "0110000"; -- E
            when "1111" => segments := "0111000"; -- F

            when others => segments := "1111111";

        end case;

        return segments;

    end function;

begin

    ------------------------------------------------
    -- PROCESS 1: State Register
    ------------------------------------------------

    state_register : process(clk, reset_n)

    begin

        if reset_n = '0' then

            current_state <= IDLE;

        elsif rising_edge(clk) then

            current_state <= next_state;

        end if;

    end process;


    ------------------------------------------------
    -- PROCESS 2: FSM Next-State Logic
    ------------------------------------------------

    next_state_logic : process(
        current_state,
        front_sensor,
        back_sensor,
        password,
        counter_wait
    )

    begin

        -- Default state
        next_state <= current_state;

        case current_state is

            when IDLE =>

                if front_sensor = '1' then

                    next_state <= WAIT_PASSWORD;

                end if;


            when WAIT_PASSWORD =>

                if counter_wait = 3 then

                    if password = "01" or password = "10" then

                        next_state <= RIGHT_PASS;

                    else

                        next_state <= WRONG_PASS;

                    end if;

                end if;


            when WRONG_PASS =>

                if password = "01" or password = "10" then

                    next_state <= RIGHT_PASS;

                end if;


            when RIGHT_PASS =>

                if front_sensor = '1' and back_sensor = '1' then

                    next_state <= STOP;

                elsif back_sensor = '1' then

                    next_state <= IDLE;

                end if;


            when STOP =>

                if password = "01" or password = "10" then

                    next_state <= RIGHT_PASS;

                end if;


            when others =>

                next_state <= IDLE;

        end case;

    end process;


    ------------------------------------------------
    -- PROCESS 3: Waiting Counter
    ------------------------------------------------

    counter_process : process(clk, reset_n)

    begin

        if reset_n = '0' then

            counter_wait <= 0;

        elsif rising_edge(clk) then

            if current_state = WAIT_PASSWORD then

                if counter_wait < 3 then

                    counter_wait <= counter_wait + 1;

                else

                    counter_wait <= 0;

                end if;

            else

                counter_wait <= 0;

            end if;

        end if;

    end process;


    ------------------------------------------------
    -- PROCESS 4: LED Blink Generator
    ------------------------------------------------

    blink_process : process(clk, reset_n)

    begin

        if reset_n = '0' then

            blink <= '0';

        elsif rising_edge(clk) then

            blink <= not blink;

        end if;

    end process;


    ------------------------------------------------
    -- PROCESS 5: Output Logic
    ------------------------------------------------

    output_process : process(current_state, blink)

    begin

        -- Default outputs
        GREEN_LED <= '0';
        RED_LED   <= '0';

        -- Blank displays
        HEX_1 <= "1111111";
        HEX_2 <= "1111111";

        case current_state is

            when IDLE =>

                GREEN_LED <= '0';
                RED_LED   <= '0';

                -- Displays blank


            when WAIT_PASSWORD =>

                GREEN_LED <= '0';
                RED_LED   <= '0';

                -- P and 1 (password requested)
                HEX_1 <= "0011000"; -- P
                HEX_2 <= seven_segment("0001");


            when WRONG_PASS =>

                RED_LED <= blink;

                -- E and r (error)
                HEX_1 <= "0110000"; -- E
                HEX_2 <= "1111010"; -- r


            when RIGHT_PASS =>

                GREEN_LED <= blink;

                -- G and o (go)
                HEX_1 <= "0100001"; -- G
                HEX_2 <= "1100010"; -- o


            when STOP =>

                RED_LED <= '1';

                -- S and t (stop)
                HEX_1 <= "0100100"; -- S
                HEX_2 <= "1110000"; -- t


            when others =>

                GREEN_LED <= '0';
                RED_LED   <= '0';

        end case;

    end process;

end Behavioral;
