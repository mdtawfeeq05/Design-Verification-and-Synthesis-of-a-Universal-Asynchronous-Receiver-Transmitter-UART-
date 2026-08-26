# Universal Asynchronous Receiver Transmitter (UART)

VLSI internship project — RTL design, functional verification, synthesis, and Static Timing Analysis (STA) of a UART transceiver.

Submitted as part of the VLSI Internship Program, Career Development Cell, Institute of Technical Education and Research, Siksha 'O' Anusandhan (Deemed to be University), Bhubaneswar (July 2026).

**Author:** Md Tawfeeq (2341020005), B. Tech. (ECE) 7th Semester

## Overview

UART is an asynchronous serial protocol: transmitter and receiver share no clock line, only an agreed baud rate. A frame consists of a start bit, 8 data bits (LSB first), and a stop bit. The line idles HIGH.

This project implements:

- **Baud tick generator** — derives a 16x-oversampled timing tick from the system clock for a configurable baud rate.
- **UART transmitter (`uart_tx`)** — a 4-state FSM (`IDLE → START → DATA → STOP`) that serializes an 8-bit input.
- **UART receiver (`uart_rx`)** — a 5-state FSM (`IDLE → START → DATA → STOP → DONE`) that detects the start bit, samples each data bit at the mid-point (16x oversampling, robust to clock drift), and reconstructs the byte.
- **Top module (`uart_top`)** — wires the three blocks together into a single TX/RX interface.

```
parallel byte ──► [uart_tx] ──► TX line ──► [uart_rx] ──► parallel byte
                       ▲                         ▲
                       └──────[baud tick]────────┘
```

## Repository Structure

```
.
├── rtl/
│   ├── baud_rate_generator.v   # 16x oversampled baud tick generator
│   ├── uart_tx.v               # UART transmitter FSM
│   ├── uart_rx.v               # UART receiver FSM (5-state, with DONE)
│   └── uart_top.v              # Top-level wrapper
├── tb/
│   ├── tb_baud_rate_generator.v
│   ├── tb_uart_tx.v
│   └── tb_uart_top.v           # Full loopback test suite (TX tied to RX)
├── synthesis/
│   ├── synth.tcl                # Design Compiler synthesis script (SAED32 RVT)
│   ├── sta_constraints.tcl      # Clock/IO delay constraints for STA
│   └── reports.md               # Area / power / QOR / STA report summary
└── docs/
    └── tawfeq.pdf               # Full original project report
```

## Transmitter FSM

```
IDLE --(tx_start)--> START --(16 ticks)--> DATA --(8 bits x 16 ticks)--> STOP --(16 ticks)--> IDLE
```
`tx` idles HIGH, drives LOW for the start bit, shifts out `b_reg[0]` (LSB first) once per bit period, then returns HIGH for the stop bit and pulses `tx_done`.

## Receiver FSM

```
IDLE --(~rx falling edge)--> START --(center @ tick 7)--> DATA --(center @ tick 15, x8 bits)--> STOP --(tick 15)--> DONE --> IDLE
```
Mid-bit sampling (tick 7 for the start bit, tick 15 thereafter) rejects line noise/glitches and tolerates minor clock-rate mismatches between transmitter and receiver. `rx_done` pulses for one cycle once `dout` is valid.

## Running the Simulation

Example flow (VCS/Verdi-style, used in the original report; adapt to your simulator):

```bash
# Compile
vlog rtl/baud_rate_generator.v rtl/uart_tx.v rtl/uart_rx.v rtl/uart_top.v tb/tb_uart_top.v

# Run
vsim -c tb_uart_top -do "run -all"
```

`tb_uart_top.v` ties `tx_pin` to `rx_pin` (loopback) and sends 7 test vectors (`0xA5, 0x55, 0x3C, 0x00, 0xFF, 0x01, 0x80`), printing `PASS`/`FAIL` per byte and a final summary.

## Synthesis & STA

Synthesized with Synopsys Design Compiler against the SAED32 RVT standard-cell library at 50 MHz (10 ns period). Summary:

| Metric | Value |
|---|---|
| Total area | 773.36 |
| Total dynamic power | 24.03 uW |
| Cell leakage power | 15.41 uW |
| Worst setup slack | 7.40 ns (MET) |
| Setup/hold violations | 0 |

Full reports: [`synthesis/reports.md`](synthesis/reports.md). Script: [`synthesis/synth.tcl`](synthesis/synth.tcl).

## Future Scope

- Configurable parity (even/odd) generation and checking
- Multi-bit stop configurations and variable payload lengths
- 16-byte hardware RX/TX FIFOs to reduce CPU interrupt load
- AMBA APB / AXI-Lite bus wrapper for SoC integration
- Clock-gating for idle-state power optimization
