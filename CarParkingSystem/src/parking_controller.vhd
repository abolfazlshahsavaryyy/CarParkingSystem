
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity parking_controller is

    port (
        clk          : in  STD_LOGIC;
        reset_n      : in  STD_LOGIC;

        front_sensor : in  STD_LOGIC;
        back_sensor  : in  STD_LOGIC;

        -- 4-bit password (0 to 15)
        password     : in  STD_LOGIC_VECTOR(3 downto 0);

        GREEN_LED    : out STD_LOGIC;
        RED_LED      : out STD_LOGIC;

        HEX_1        : out STD_LOGIC_VECTOR(6 downto 0);
        HEX_2        : out STD_LOGIC_VECTOR(6 downto 0)
    );

end parking_controller;


architecture Behavioral of parking_controller is

    ------------------------------------------------
    -- CONSTANTS
    ------------------------------------------------

    constant MAX_ATTEMPTS : INTEGER := 3;

    -- Correct password = 7
    constant CORRECT_PASSWORD : STD_LOGIC_VECTOR(3 downto 0) := "0111";


    ------------------------------------------------
    -- FSM STATES
    ------------------------------------------------

    type state_type is (
        IDLE,
        WAIT_PASSWORD,
        WRONG_PASS,
        RIGHT_PASS,
        STOP,
        LOCKED
    );

    signal current_state : state_type := IDLE;
    signal next_state    : state_type := IDLE;


    ------------------------------------------------
    -- COUNTERS
    ------------------------------------------------

    -- Password waiting counter
    signal counter_wait : INTEGER RANGE 0 TO 3 := 0;

    -- Number of incorrect password attempts
    signal wrong_attempts : INTEGER RANGE 0 TO MAX_ATTEMPTS := 0;

    -- Time counter for displaying E1 or E2
    signal retry_counter : INTEGER RANGE 0 TO 3 := 0;


    ------------------------------------------------
    -- LED BLINK SIGNAL
    ------------------------------------------------

    signal blink : STD_LOGIC := '0';


    ------------------------------------------------
    -- SEVEN SEGMENT DECODER
    -- Active-low, segment order: abcdefg
    ------------------------------------------------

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
    -- PROCESS 1: STATE REGISTER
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
    -- PROCESS 2: FSM NEXT STATE LOGIC
    ------------------------------------------------

    next_state_logic : process(
        current_state,
        front_sensor,
        back_sensor,
        password,
        counter_wait,
        wrong_attempts,
        retry_counter
    )

    begin

        next_state <= current_state;

        case current_state is

            ----------------------------------------
            -- IDLE
            ----------------------------------------

            when IDLE =>

                if front_sensor = '1' then

                    next_state <= WAIT_PASSWORD;

                end if;


            ----------------------------------------
            -- WAIT PASSWORD
            ----------------------------------------

            when WAIT_PASSWORD =>

                if counter_wait = 3 then

                    if password = CORRECT_PASSWORD then

                        next_state <= RIGHT_PASS;

                    elsif wrong_attempts >= MAX_ATTEMPTS - 1 then

                        next_state <= LOCKED;

                    else

                        next_state <= WRONG_PASS;

                    end if;

                end if;


            ----------------------------------------
            -- WRONG PASSWORD
            ----------------------------------------

            when WRONG_PASS =>

                if password = CORRECT_PASSWORD then

                    next_state <= RIGHT_PASS;

                elsif retry_counter = 3 then

                    -- Return to password entry
                    next_state <= WAIT_PASSWORD;

                else

                    -- Continue displaying E1 or E2
                    next_state <= WRONG_PASS;

                end if;


            ----------------------------------------
            -- CORRECT PASSWORD
            ----------------------------------------

            when RIGHT_PASS =>

                if front_sensor = '1' and back_sensor = '1' then

                    next_state <= STOP;

                elsif back_sensor = '1' then

                    next_state <= IDLE;

                end if;


            ----------------------------------------
            -- STOP
            ----------------------------------------

            when STOP =>

                if password = CORRECT_PASSWORD then

                    next_state <= RIGHT_PASS;

                end if;


            ----------------------------------------
            -- LOCKED
            ----------------------------------------

            when LOCKED =>

                -- Only reset can unlock the system
                next_state <= LOCKED;


            ----------------------------------------
            -- DEFAULT
            ----------------------------------------

            when others =>

                next_state <= IDLE;

        end case;

    end process;


    ------------------------------------------------
    -- PROCESS 3: PASSWORD WAITING COUNTER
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
    -- PROCESS 4: WRONG PASSWORD ATTEMPT COUNTER
    ------------------------------------------------

    attempt_counter_process : process(clk, reset_n)

    begin

        if reset_n = '0' then

            wrong_attempts <= 0;

        elsif rising_edge(clk) then

            case current_state is

                when WAIT_PASSWORD =>

                    if counter_wait = 3 then

                        if password = CORRECT_PASSWORD then

                            wrong_attempts <= 0;

                        elsif wrong_attempts < MAX_ATTEMPTS then

                            wrong_attempts <= wrong_attempts + 1;

                        end if;

                    end if;


                when WRONG_PASS =>

                    if password = CORRECT_PASSWORD then

                        wrong_attempts <= 0;

                    end if;


                when IDLE | RIGHT_PASS =>

                    wrong_attempts <= 0;


                when others =>

                    -- Keep the count in STOP and LOCKED
                    null;

            end case;

        end if;

    end process;


    ------------------------------------------------
    -- PROCESS 5: RETRY COUNTER
    -- Controls how long E1 and E2 are displayed
    ------------------------------------------------

    retry_counter_process : process(clk, reset_n)

    begin

        if reset_n = '0' then

            retry_counter <= 0;

        elsif rising_edge(clk) then

            if current_state = WRONG_PASS then

                if retry_counter < 3 then

                    retry_counter <= retry_counter + 1;

                else

                    retry_counter <= 0;

                end if;

            else

                retry_counter <= 0;

            end if;

        end if;

    end process;


    ------------------------------------------------
    -- PROCESS 6: LED BLINK GENERATOR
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
    -- PROCESS 7: OUTPUT LOGIC
    ------------------------------------------------

    output_process : process(current_state, blink, wrong_attempts)

    begin

        GREEN_LED <= '0';
        RED_LED   <= '0';

        -- Blank displays by default
        HEX_1 <= "1111111";
        HEX_2 <= "1111111";


        case current_state is

            ----------------------------------------
            -- IDLE
            ----------------------------------------

            when IDLE =>

                GREEN_LED <= '0';
                RED_LED   <= '0';


            ----------------------------------------
            -- WAIT PASSWORD
            ----------------------------------------

            when WAIT_PASSWORD =>

                GREEN_LED <= '0';
                RED_LED   <= '0';

                -- P and 1
                HEX_1 <= "0011000";
                HEX_2 <= seven_segment("0001");


            ----------------------------------------
            -- WRONG PASSWORD
            ----------------------------------------

            when WRONG_PASS =>

                RED_LED <= blink;

                -- E and attempt number
                HEX_1 <= "0110000";

                HEX_2 <= seven_segment(
                    std_logic_vector(to_unsigned(wrong_attempts, 4))
                );


            ----------------------------------------
            -- RIGHT PASSWORD
            ----------------------------------------

            when RIGHT_PASS =>

                GREEN_LED <= blink;

                -- G and o
                HEX_1 <= "0100001";
                HEX_2 <= "1100010";


            ----------------------------------------
            -- STOP
            ----------------------------------------

            when STOP =>

                RED_LED <= '1';

                -- S and t
                HEX_1 <= "0100100";
                HEX_2 <= "1110000";


            ----------------------------------------
            -- LOCKED
            ----------------------------------------

            when LOCKED =>

                GREEN_LED <= '0';
                RED_LED   <= '1';

                -- L and o
                HEX_1 <= "1110001";
                HEX_2 <= "1100010";


            ----------------------------------------
            -- DEFAULT
            ----------------------------------------

            when others =>

                GREEN_LED <= '0';
                RED_LED   <= '0';

        end case;

    end process;

end Behavioral;
