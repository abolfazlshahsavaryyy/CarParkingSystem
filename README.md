# Car Parking System Using VHDL and FSM

A digital car parking controller implemented using VHDL and a Finite State Machine (FSM).

The project simulates a parking entrance control system using vehicle sensors, password validation, LEDs, and seven-segment displays.

## Features

- FSM-based parking controller
- Five operating states:
  - IDLE
  - WAIT_PASSWORD
  - WRONG_PASS
  - RIGHT_PASS
  - STOP
- Two vehicle sensors:
  - `front_sensor`
  - `back_sensor`
- Password validation:
  - `01` and `10` are valid passwords.
  - `00` and `11` are invalid passwords.
- Four-clock-cycle password checking delay
- Green and red LED indicators
- Seven-segment display outputs
- VHDL testbench for functional simulation

## Project Structure

```text
CarParkingSystem/
├── src/
│   └── parking_controller.vhd
├── testbench/
│   └── parking_controller_tb.vhd
├── docs/
│   └── project_report.pdf
├── simulation/
│   └── parking_system.awc
├── README.md
└── .gitignore
```

## Requirements

- Windows
- Aldec Active-HDL 13.0 or a compatible VHDL simulator
- VHDL-2008 compatible simulator recommended

## How to Run the Simulation

1. Clone or download this repository.
2. Open Active-HDL.
3. Create or open a workspace.
4. Add `src/parking_controller.vhd` to the design.
5. Add `testbench/parking_controller_tb.vhd`.
6. Compile the VHDL files.
7. Set `parking_controller_tb` as the simulation top-level.
8. Initialize the simulation.
9. Add the testbench and DUT signals to the waveform.
10. Run the simulation.

The testbench generates a 10 ns clock period (100 MHz) and applies different input scenarios to test the parking controller.

## Inputs

| Signal | Description |
|---|---|
| `clk` | System clock |
| `reset_n` | Active-low reset |
| `front_sensor` | Detects an approaching vehicle |
| `back_sensor` | Detects a vehicle passing through the gate |
| `password` | Two-bit password input |

## Outputs

| Signal | Description |
|---|---|
| `GREEN_LED` | Indicates permission to enter |
| `RED_LED` | Indicates an invalid password or stop condition |
| `HEX_1` | First seven-segment display |
| `HEX_2` | Second seven-segment display |

## License

This project is available under the MIT License. See [LICENSE](LICENSE) for details.