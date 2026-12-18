# Interrupt-driven UART driver + command shell (register-level C, ATmega328P)

Bare-metal UART driver for the ATmega328P (Arduino Uno) with no Arduino core and no HAL.
Written to compare against my own Verilog UART (RTL) and to show the firmware side of the same protocol.

## Features
- Register-level init: baud divisor computed from F_CPU, double-speed mode, 8N1
- Interrupt-driven RX and TX with SPSC ring buffers (`volatile` indices, no locks)
- ISR error handling: framing (FE0), overrun (DOR0), parity (UPE0) counted, bad bytes dropped
- RX overflow counter when the ring is full
- Hardware-independent line assembler + command table (`HELP`, `LED ON|OFF`, `STATS`)
- Host tests of the ring buffer and parser, clean under ASan + UBSan

## Baud rate math (16 MHz)
| Mode | UBRR | Actual baud | Error |
|------|------|-------------|-------|
| Normal | 8  | 111111 | -3.55 % |
| U2X    | 16 | 117647 | +2.12 % |

U2X is used because it has the smaller error. Formula: `UBRR = F_CPU / (8 * baud) - 1` (rounded).

## Layout
    inc/ring_buffer.h  src/ring_buffer.c   SPSC byte ring buffer
    inc/uart.h         src/uart_avr.c      USART0 driver (registers + ISRs)
    inc/cmd.h          src/cmd.c           line assembler + command dispatch
    src/main.c                             demo shell
    test/test_host.c                       host tests

## Build and run
    make test    # host tests with -fsanitize=address,undefined
    make avr     # needs avr-gcc, avr-libc -> build/firmware.hex

Simulation: open the folder in VS Code with the Wokwi extension, run `make avr`, then start the simulation.
Open the serial monitor at 115200 and type `HELP`, `LED ON`, `STATS`.

## Verification status
- Host tests: ring buffer (full/empty/index wrap) and parser (CRLF, case, args, backspace, overflow): pass.
- AVR build: compiles with `-Wall -Wextra -Werror`.
- Wokwi: boot banner and prompt confirmed on the simulated Uno (TX path, 115200 baud).
- simavr (cycle-accurate AVR simulator) with scripted keystrokes: full RX path verified (`HELP`, `LED ON/OFF`, `STATS`, unknown command). Transcript: `docs/simavr_session.txt`, harness: `test/simavr_harness.c`.

## Comparison with the Verilog UART
<fill in: same frame format, baud divisor vs. my RTL baud generator, measured bit time in Wokwi's logic analyzer vs. testbench>

## Possible extensions
DMA-free TX/RX are done; next: framed protocol with CRC, an AT-command layer on top with timeouts, port to a Cortex-M in Renode.
