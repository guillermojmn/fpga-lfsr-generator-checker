"""
Cocotb testbench for generator_checker_top.

Tests the full hardware loopback: the LFSR generator produces a pseudo-random
sequence, the demux routes it to a physical output pin, and the checker
validates the signal received back on pin_in.

Two test cases:
  - sw=0: pin_out_1 -> pin_in loopback
  - sw=1: pin_out_2 -> pin_in loopback

Both cases run for N_TEST_CYCLES clock cycles and assert that error=0
and bit_ok=1 on every cycle.

Requirements:
  GHDL >= 0.37 or compatible simulator (see Makefile)
  cocotb >= 1.8
"""

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import RisingEdge, FallingEdge, ClockCycles

# 100k cycles = 2 ms @ 50 MHz — enough to cover several full LFSR periods
N_TEST_CYCLES = 100_000


async def reset_dut(dut):
    """Apply synchronous reset for 10 cycles then release."""
    dut.rst.value    = 1
    dut.en.value     = 0
    dut.sw.value     = 0
    dut.pin_in.value = 0
    await ClockCycles(dut.clk, 10)
    dut.rst.value = 0
    await RisingEdge(dut.clk)


async def loopback(dut):
    """
    Simulate a physical cable:
    pin_in receives the active output pin according to sw.
    Updated on every falling edge to be stable at the next rising edge.
    """
    while True:
        await FallingEdge(dut.clk)
        if dut.sw.value == 0:
            dut.pin_in.value = int(dut.pin_out_1.value)
        else:
            dut.pin_in.value = int(dut.pin_out_2.value)


async def check_no_errors(dut, n_cycles):
    """Assert error=0 and bit_ok=1 for n_cycles consecutive rising edges."""
    for i in range(n_cycles):
        await RisingEdge(dut.clk)
        assert dut.error.value  == 0, f"error='1' at cycle {i}"
        assert dut.bit_ok.value == 1, f"bit_ok='0' at cycle {i}"


@cocotb.test()
async def test_loopback_sw0(dut):
    """sw=0: route pin_out_1 -> pin_in and verify no errors."""
    cocotb.start_soon(Clock(dut.clk, 20, units="ns").start())  # 50 MHz
    await reset_dut(dut)
    dut.en.value = 1
    cocotb.start_soon(loopback(dut))
    await ClockCycles(dut.clk, 5)

    dut.sw.value = 0
    await ClockCycles(dut.clk, 5)
    await check_no_errors(dut, N_TEST_CYCLES)
    dut._log.info("PASS — sw=0 loopback: no errors in %d cycles", N_TEST_CYCLES)


@cocotb.test()
async def test_loopback_sw1(dut):
    """sw=1: route pin_out_2 -> pin_in and verify no errors."""
    cocotb.start_soon(Clock(dut.clk, 20, units="ns").start())  # 50 MHz
    await reset_dut(dut)
    dut.en.value = 1
    cocotb.start_soon(loopback(dut))
    await ClockCycles(dut.clk, 5)

    dut.sw.value = 1
    await ClockCycles(dut.clk, 5)
    await check_no_errors(dut, N_TEST_CYCLES)
    dut._log.info("PASS — sw=1 loopback: no errors in %d cycles", N_TEST_CYCLES)
