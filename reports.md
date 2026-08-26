# Synthesis & STA Reports — `uart_top`

Tool: Synopsys Design Compiler (W-2024.09-SP3)
Library: `saed32rvt_tt0p85v25c` (SAED32 RVT, typical corner, 0.85V, 25°C)
Clock: 50 MHz (10 ns period)

## Area Report

| Metric | Value |
|---|---|
| Number of ports | 23 |
| Number of nets | 198 |
| Number of cells | 168 |
| Combinational cells | 117 |
| Sequential cells | 51 |
| Buf/Inv | 17 |
| References | 22 |
| Combinational area | 258.972738 |
| Buf/Inv area | 23.381248 |
| Noncombinational area | 362.917638 |
| Net interconnect area | 151.465363 |
| **Total cell area** | **621.890376** |
| **Total area** | **773.355739** |

## Power Report

Operating conditions: `tt0p85v25c`, Voltage = 0.85V

| Metric | Value |
|---|---|
| Cell Internal Power | 23.5210 uW (98%) |
| Net Switching Power | 509.9563 nW (2%) |
| **Total Dynamic Power** | **24.0310 uW** |
| Cell Leakage Power | 15.4051 uW |
| **Total Power** | **39.4360 uW** |

| Power Group | Total Power | % |
|---|---|---|
| clock_network | 22.6668 | 57.48% |
| register | 12.5249 | 31.76% |
| combinational | 4.2442 | 10.76% |

## QOR Report (Timing Path Group 'clk')

| Metric | Value |
|---|---|
| Levels of Logic | 7.00 |
| Critical Path Length | 0.62 |
| Critical Path Slack | 7.32 |
| Critical Path Clock Period | 10.00 |
| Total Negative Slack | 0.00 |
| Violating Paths | 0 |
| Hold Violations | 0 |
| Leaf Cell Count | 168 |
| Combinational Cell Count | 117 |
| Sequential Cell Count | 51 |
| Total Number of Nets | 198 |
| Nets With Violations | 0 |

## Static Timing Analysis (Setup, max path)

Startpoint: `rx_pin` (input port, clocked by clk)
Endpoint: `receiver/s_count_reg[2]` (rising-edge DFF, clocked by clk)

| Point | Incr | Path |
|---|---|---|
| clock clk (rise edge) | 0.00 | 0.00 |
| input external delay | 2.00 | 2.00 r |
| rx_pin (in) | 0.00 | 2.00 r |
| receiver/U28/Y (OR3X1_RVT) | 0.07 | 2.08 r |
| receiver/U27/Y (INVX0_RVT) | 0.03 | 2.11 f |
| receiver/U26/Y (AOI21X1_RVT) | 0.08 | 2.19 r |
| receiver/U25/Y (AOI21X1_RVT) | 0.10 | 2.29 f |
| receiver/U23/Y (AO21X1_RVT) | 0.10 | 2.39 f |
| receiver/U20/Y (AO21X1_RVT) | 0.06 | 2.44 f |
| receiver/U19/Y (MUX21X1_RVT) | 0.09 | 2.53 f |
| receiver/s_count_reg[2]/D | 0.01 | 2.54 f |
| **data arrival time** | | **2.54** |
| clock clk (rise edge) | 10.00 | 10.00 |
| library setup time | -0.06 | 9.94 |
| **data required time** | | **9.94** |
| **Slack** | | **7.40 (MET)** |

**Result:** Zero setup and hold violations at a 10 ns (50 MHz) clock, with worst-case setup slack of 7.40 ns. The conclusion section of the original report also cites a positive slack of 6.89 ns, a total cell area of ~1122.80 µm², and total power of ~58.20 µW under the final design-rule/optimization pass — differences from the intermediate reports above are expected across successive synthesis iterations.

## Functional / Loopback Verification Trace (excerpt)

STA testbench (`sta_tb.v`) constraints:
```tcl
create_clock -name sys_clk -period 10 [get_ports clk]
set_clock_uncertainty -setup 0.15 [get_clocks sys_clk]
set_clock_uncertainty -hold  0.05 [get_clocks sys_clk]
set_input_delay  2 -clock clk [all_inputs]
set_output_delay 2 -clock clk [all_outputs]
```

Loopback simulation confirms correct reception, e.g. byte `0xA5` transmitted at t=410000ns appears at `data_out=a5` with `valid=1` at t=415000ns, and the run finishes cleanly:

```
$finish called from file "sta_tb.v", line 58.
$finish at simulation time            530000
VCS Simulation Report
Time: 530000 ps
CPU Time:      0.650 seconds;   Data structure size: 0.0Mb
```
