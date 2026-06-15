# FPGA LFSR Generator & Checker

Hardware loopback test IP core for FPGA physical I/O pins, implemented in VHDL.

A **25-bit Fibonacci LFSR** (`x²⁵ + x²² + 1`) generates a pseudo-random bit sequence with a period of 2²⁵ − 1 = **33,554,431 cycles** (~671 ms @ 50 MHz). The sequence is routed to a physical output pin and read back on an input pin. A replica LFSR in the checker validates every received bit in real-time.

Tested on **Xilinx ZCU216 RFSoC** (xczu49dr-ffvf1760-2-e).

---

## Block diagram

```
              ┌─────────────────────────────────────────────────┐
              │              generator_checker_top              │
              │                                                 │
  clk ───────►│                  ┌───────────┐                 │
  rst ───────►│                  │           ├──► pin_out_1    │──── cable ──┐
  en  ───────►│──► bit_generator─►   demux   │                │             │
  sw  ───────►│                  │           ├──► pin_out_2    │──── cable ──┤
              │                  └───────────┘                 │             │
              │                                                 │             │
              │   pin_in ◄──────────────────────────────────────│─────────────┘
              │      │                                          │
              │      ▼                                          │
              │  bit_checker ──► bit_ok                        │
              │               ──► error                        │
              └─────────────────────────────────────────────────┘
```

The `sw` input selects which output pin is active. Connect `pin_out_1` or `pin_out_2` to `pin_in` with a physical cable to complete the loopback.

---

## Repository structure

```
fpga-lfsr-generator-checker/
├── src/
│   ├── bit_generator.vhd          # 25-bit Fibonacci LFSR generator
│   ├── bit_checker.vhd            # Replica LFSR with bit comparison
│   ├── demux.vhd                  # Registered 1-to-2 demultiplexer
│   └── generator_checker_top.vhd  # Top-level wrapper
├── test/
│   ├── test_generator_checker.py  # Cocotb tests (sw=0 and sw=1)
│   └── Makefile                   # Simulation build (GHDL)
├── sim/
│   └── tb_gen_chk.vhd             # VHDL testbench (pure VHDL simulation)
├── constr/
│   └── gen_chk.xdc                # Pin constraints for ZCU216
└── .gitlab-ci.yml                 # CI pipeline (cocotb + GHDL)
```

---

## LFSR design

| Parameter        | Value                          |
|-----------------|-------------------------------|
| Length           | 25 bits                        |
| Polynomial       | x²⁵ + x²² + 1                 |
| Taps             | bit[24] ⊕ bit[21] (feedback)  |
| Output           | bit[24] ⊕ bit[12]              |
| Period           | 2²⁵ − 1 = 33,554,431 cycles   |
| Period @ 50 MHz  | ~671 ms                        |
| Default seed     | `1010101010101010101010101`    |

The checker uses a **1-cycle pipeline register** (`expected_ret1`) to compensate for the output latency of the generator.

---

## Simulation

### Requirements

- [GHDL](https://ghdl.github.io/ghdl/) ≥ 0.37
- [cocotb](https://www.cocotb.org/) ≥ 1.8
- Python ≥ 3.8

### Run cocotb tests

```bash
cd test
make
```

This runs two test cases for 100,000 cycles each (2 ms @ 50 MHz):

| Test                   | Description                          |
|------------------------|--------------------------------------|
| `test_loopback_sw0`    | sw=0: pin_out_1 → pin_in loopback   |
| `test_loopback_sw1`    | sw=1: pin_out_2 → pin_in loopback   |

Results are written to `test/results.xml` (JUnit format).  
Waveform is saved to `test/wave.ghw` — open with [GTKWave](http://gtkwave.sourceforge.net/).

### Run VHDL testbench (pure VHDL, no cocotb)

```bash
ghdl -a --std=93 sim/tb_gen_chk.vhd src/*.vhd
ghdl -e --std=93 tb_gen_chk
ghdl -r --std=93 tb_gen_chk --wave=wave.ghw
```

---

## Synthesis

1. Open Vivado and create a new project targeting your board.
2. Add all files in `src/` as design sources.
3. Add `constr/gen_chk.xdc` as a constraint file (edit pin assignments for your board).
4. Run synthesis and implementation.

> **Note:** The included XDC targets the ZCU216 RFSoC. Adjust `PACKAGE_PIN` values for other boards.

---

## Generic parameters

| Generic   | Default                     | Description                    |
|-----------|-----------------------------|--------------------------------|
| `G_SEED`  | `1010101010101010101010101`  | LFSR initial seed (must be non-zero) |

The same seed must be used in both `bit_generator` and `bit_checker`. Changing the seed does not affect correctness as long as both sides match.

---

## License

MIT License — see [LICENSE](LICENSE) for details.
