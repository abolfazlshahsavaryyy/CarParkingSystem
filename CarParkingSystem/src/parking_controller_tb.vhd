
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity parking_controller_tb is
end parking_controller_tb;


architecture Simulation of parking_controller_tb is

    ------------------------------------------------
    -- INPUT SIGNALS
    ------------------------------------------------

    signal clk          : STD_LOGIC := '0';
    signal reset_n      : STD_LOGIC := '0';

    signal front_sensor : STD_LOGIC := '0';
    signal back_sensor  : STD_LOGIC := '0';

    -- 4-bit password: 0 to 15
    -- Correct password = 7 (0111)
    signal password     : STD_LOGIC_VECTOR(3 downto 0) := "0000";


    ------------------------------------------------
    -- OUTPUT SIGNALS
    ------------------------------------------------

    signal GREEN_LED    : STD_LOGIC;
    signal RED_LED      : STD_LOGIC;

    signal HEX_1        : STD_LOGIC_VECTOR(6 downto 0);
    signal HEX_2        : STD_LOGIC_VECTOR(6 downto 0);


begin

    ------------------------------------------------
    -- DUT: DEVICE UNDER TEST
    ------------------------------------------------

    DUT : entity work.parking_controller(Behavioral)

        port map (

            clk          => clk,
            reset_n      => reset_n,

            front_sensor => front_sensor,
            back_sensor  => back_sensor,

            password     => password,

            GREEN_LED    => GREEN_LED,
            RED_LED      => RED_LED,

            HEX_1        => HEX_1,
            HEX_2        => HEX_2

        );


    ------------------------------------------------
    -- CLOCK GENERATOR
    -- Clock period = 10 ns
    ------------------------------------------------

    clock_process : process

    begin

        while true loop

            clk <= '0';
            wait for 5 ns;

            clk <= '1';
            wait for 5 ns;

        end loop;

    end process;


    ------------------------------------------------
    -- TEST SCENARIOS
    ------------------------------------------------

    stimulus_process : process

    begin

        report "================================";
        report "PARKING SYSTEM SIMULATION START";
        report "================================";


        ------------------------------------------------
        -- TEST 1: INITIAL RESET
        ------------------------------------------------

        reset_n <= '0';

        front_sensor <= '0';
        back_sensor  <= '0';
        password     <= "0000";

        wait for 20 ns;

        wait until falling_edge(clk);

        reset_n <= '1';

        report "TEST 1: Reset completed";


        ------------------------------------------------
        -- TEST 2: FIRST VEHICLE APPROACHES
        ------------------------------------------------

        wait until falling_edge(clk);

        front_sensor <= '1';

        report "TEST 2: Vehicle detected";

        wait until falling_edge(clk);

        front_sensor <= '0';


        ------------------------------------------------
        -- TEST 3: FIRST INCORRECT PASSWORD
        -- Password = 5 (0101)
        ------------------------------------------------

        password <= "0101";

        for i in 1 to 4 loop

            wait until rising_edge(clk);

        end loop;

        wait for 1 ns;

        assert HEX_1 = "0110000" and
               HEX_2 = "1001111"

            report "ERROR: Wrong password state (E1) was not reached"

            severity error;

        report "TEST 3: Wrong password 5 detected (E1)";


        ------------------------------------------------
        -- TEST 4: ENTER CORRECT PASSWORD
        -- Password = 7 (0111)
        ------------------------------------------------

        wait until falling_edge(clk);

        password <= "0111";

        wait until rising_edge(clk);

        wait for 1 ns;

        assert HEX_1 = "0100001"

            report "ERROR: Correct password was not accepted"

            severity error;

        report "TEST 4: Correct password 7 accepted";


        ------------------------------------------------
        -- TEST 5: BOTH SENSORS BECOME ACTIVE
        ------------------------------------------------

        wait until falling_edge(clk);

        front_sensor <= '1';
        back_sensor  <= '1';

        wait until rising_edge(clk);

        wait for 1 ns;

        assert HEX_1 = "0100100"

            report "ERROR: STOP state was not reached"

            severity error;

        report "TEST 5: STOP state reached";


        ------------------------------------------------
        -- TEST 6: CORRECT PASSWORD IN STOP
        ------------------------------------------------

        wait until falling_edge(clk);

        password <= "0111";

        wait until rising_edge(clk);

        wait for 1 ns;

        assert HEX_1 = "0100001"

            report "ERROR: STOP did not return to RIGHT_PASS"

            severity error;

        report "TEST 6: STOP released";


        ------------------------------------------------
        -- TEST 7: FIRST VEHICLE PASSES
        ------------------------------------------------

        wait until falling_edge(clk);

        front_sensor <= '0';
        back_sensor  <= '1';

        wait until rising_edge(clk);

        wait for 1 ns;

        assert HEX_1 = "1111111"

            report "ERROR: System did not return to IDLE"

            severity error;

        report "TEST 7: Vehicle passed, system returned to IDLE";


        ------------------------------------------------
        -- TEST 8: SECOND VEHICLE APPROACHES
        ------------------------------------------------

        wait until falling_edge(clk);

        back_sensor  <= '0';
        front_sensor <= '1';

        wait until falling_edge(clk);

        front_sensor <= '0';

        password <= "0111";

        for i in 1 to 4 loop

            wait until rising_edge(clk);

        end loop;

        wait for 1 ns;

        assert HEX_1 = "0100001"

            report "ERROR: Second valid password was not accepted"

            severity error;

        report "TEST 8: Second valid password accepted";


        ------------------------------------------------
        -- TEST 9: SECOND VEHICLE PASSES
        ------------------------------------------------

        wait until falling_edge(clk);

        back_sensor <= '1';

        wait until rising_edge(clk);

        wait for 1 ns;

        assert HEX_1 = "1111111"

            report "ERROR: Final IDLE state was not reached"

            severity error;

        report "TEST 9: Second vehicle passed";


        ------------------------------------------------
        -- TEST 10: THREE INCORRECT PASSWORD ATTEMPTS
        ------------------------------------------------

        wait until falling_edge(clk);

        back_sensor  <= '0';
        front_sensor <= '1';

        password <= "0101";

        wait until falling_edge(clk);

        front_sensor <= '0';


        ------------------------------------------------
        -- TEST 10a: ATTEMPT 1
        -- Password = 5 (0101)
        ------------------------------------------------

        for i in 1 to 4 loop

            wait until rising_edge(clk);

        end loop;

        wait for 1 ns;

        assert HEX_1 = "0110000" and
               HEX_2 = "1001111"

            report "ERROR: Attempt 1 did not show E1"

            severity error;

        report "TEST 10a: Wrong attempt 1 detected (E1)";


        ------------------------------------------------
        -- TEST 10b: ATTEMPT 2
        -- Password = 3 (0011)
        ------------------------------------------------

        wait until falling_edge(clk);

        password <= "0011";

        -- Four cycles for retry
        -- Four cycles for next password entry

        for i in 1 to 8 loop

            wait until rising_edge(clk);

        end loop;

        wait for 1 ns;

        assert HEX_1 = "0110000" and
               HEX_2 = "0010010"

            report "ERROR: Attempt 2 did not show E2"

            severity error;

        report "TEST 10b: Wrong attempt 2 detected (E2)";


        ------------------------------------------------
        -- TEST 10c: ATTEMPT 3
        -- Password = 8 (1000)
        ------------------------------------------------

        wait until falling_edge(clk);

        password <= "1000";

        -- Four cycles for retry
        -- Four cycles for next password entry

        for i in 1 to 8 loop

            wait until rising_edge(clk);

        end loop;

        wait for 1 ns;

        assert HEX_1 = "1110001" and
               HEX_2 = "1100010" and
               RED_LED = '1' and
               GREEN_LED = '0'

            report "ERROR: System did not enter LOCKED state"

            severity error;

        report "TEST 10c: Third wrong attempt detected, system LOCKED";


        ------------------------------------------------
        -- TEST 11: VALID PASSWORD WHILE LOCKED
        -- Password = 7 (0111)
        ------------------------------------------------

        wait until falling_edge(clk);

        password <= "0111";

        wait until rising_edge(clk);

        wait for 1 ns;

        assert HEX_1 = "1110001" and
               HEX_2 = "1100010" and
               RED_LED = '1'

            report "ERROR: System unlocked without reset"

            severity error;

        report "TEST 11: Valid password rejected while LOCKED";


        ------------------------------------------------
        -- TEST 12: RESET UNLOCKS THE SYSTEM
        ------------------------------------------------

        wait until falling_edge(clk);

        reset_n <= '0';

        wait for 20 ns;

        wait until falling_edge(clk);

        reset_n <= '1';

        wait for 1 ns;

        assert HEX_1 = "1111111" and
               HEX_2 = "1111111" and
               RED_LED = '0'

            report "ERROR: Reset did not unlock system to IDLE"

            severity error;

        report "TEST 12: System unlocked via reset and returned to IDLE";


        ------------------------------------------------
        -- SIMULATION COMPLETED
        ------------------------------------------------

        report "================================";
        report "ALL PARKING SYSTEM TESTS COMPLETED";
        report "================================";

        wait;

    end process;

end Simulation;
