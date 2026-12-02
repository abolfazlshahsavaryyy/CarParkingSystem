
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity parking_controller_tb is
end parking_controller_tb;


architecture Simulation of parking_controller_tb is

    -- Input signals
    signal clk          : STD_LOGIC := '0';
    signal reset_n      : STD_LOGIC := '0';

    signal front_sensor : STD_LOGIC := '0';
    signal back_sensor  : STD_LOGIC := '0';

    signal password     : STD_LOGIC_VECTOR(1 downto 0) := "00";

    -- Output signals
    signal GREEN_LED    : STD_LOGIC;
    signal RED_LED      : STD_LOGIC;

    signal HEX_1        : STD_LOGIC_VECTOR(6 downto 0);
    signal HEX_2        : STD_LOGIC_VECTOR(6 downto 0);

begin

    ------------------------------------------------
    -- DUT: Device Under Test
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

        -- TEST 1: Initial Reset

        reset_n <= '0';

        front_sensor <= '0';
        back_sensor  <= '0';
        password     <= "00";

        wait for 20 ns;

        wait until falling_edge(clk);

        reset_n <= '1';

        report "TEST 1: Reset completed";


        -- TEST 2: Vehicle approaches

        wait until falling_edge(clk);

        front_sensor <= '1';

        report "TEST 2: Vehicle detected";


        -- Remove front sensor after detection

        wait until falling_edge(clk);

        front_sensor <= '0';

        -- Wait for four clock cycles

        for i in 1 to 4 loop

            wait until rising_edge(clk);

        end loop;

        wait for 1 ns;

        -- Incorrect password should show E

        assert HEX_1 = "0110000"

            report "ERROR: Wrong password state was not reached"

            severity error;

        report "TEST 3: Wrong password detected";


        -- TEST 4: Enter correct password

        wait until falling_edge(clk);

        password <= "01";

        wait until rising_edge(clk);

        wait for 1 ns;

        -- G indicates permission to enter

        assert HEX_1 = "0100001"

            report "ERROR: Correct password was not accepted"

            severity error;

        report "TEST 4: Correct password accepted";


        -- TEST 5: Both sensors become active

        wait until falling_edge(clk);

        front_sensor <= '1';
        back_sensor  <= '1';

        wait until rising_edge(clk);

        wait for 1 ns;

        -- S indicates STOP

        assert HEX_1 = "0100100"

            report "ERROR: STOP state was not reached"

            severity error;

        report "TEST 5: STOP state reached";


        -- TEST 6: Correct password in STOP

        wait until falling_edge(clk);

        password <= "10";

        wait until rising_edge(clk);

        wait for 1 ns;

        assert HEX_1 = "0100001"

            report "ERROR: STOP did not return to RIGHT_PASS"

            severity error;

        report "TEST 6: STOP released";


        -- TEST 7: Vehicle passes through the gate

        wait until falling_edge(clk);

        front_sensor <= '0';
        back_sensor  <= '1';

        wait until rising_edge(clk);

        wait for 1 ns;

        -- Blank display indicates IDLE

        assert HEX_1 = "1111111"

            report "ERROR: System did not return to IDLE"

            severity error;

        report "TEST 7: Vehicle passed, system returned to IDLE";


        -- TEST 8: Second vehicle approaches

        wait until falling_edge(clk);

        back_sensor  <= '0';
        front_sensor <= '1';

        wait until falling_edge(clk);

        front_sensor <= '0';

        -- Second vehicle uses password 10

        password <= "10";

        -- Wait four cycles

        for i in 1 to 4 loop

            wait until rising_edge(clk);

        end loop;

        wait for 1 ns;

        assert HEX_1 = "0100001"

            report "ERROR: Second valid password was not accepted"

            severity error;

        report "TEST 8: Second valid password accepted";


        -- TEST 9: Second vehicle passes

        wait until falling_edge(clk);

        back_sensor <= '1';

        wait until rising_edge(clk);

        wait for 1 ns;

        assert HEX_1 = "1111111"

            report "ERROR: Final IDLE state was not reached"

            severity error;

        report "TEST 9: Second vehicle passed";


        -- Simulation completed

        report "================================";
        report "ALL PARKING SYSTEM TESTS COMPLETED";
        report "================================";

        wait;

    end process;

end Simulation;
