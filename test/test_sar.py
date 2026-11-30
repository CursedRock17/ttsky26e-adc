# SPDX-License-Identifier: Apache-2.0
"""cocotb tests for src/digital/sar_logic.v with an ideal comparator."""

import random

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import ClockCycles, RisingEdge, with_timeout

# one conversion = SAMPLE_CYCLES (4) + 16 + 1 = 21 clocks = 2.1 us at 10 MHz,
# plus the 2-flop start synchronizer
CONVERSION_TIMEOUT_NS = 4000


async def reset(dut):
    dut.start.value = 0
    dut.cont.value = 0
    dut.vin_code.value = 0
    dut.rst_n.value = 0
    await ClockCycles(dut.clk, 5)
    dut.rst_n.value = 1
    await ClockCycles(dut.clk, 2)


async def convert(dut, code):
    dut.vin_code.value = code
    dut.start.value = 1
    await ClockCycles(dut.clk, 2)
    dut.start.value = 0
    while True:
        await with_timeout(RisingEdge(dut.clk), CONVERSION_TIMEOUT_NS, "ns")
        if dut.done.value == 1:
            break
    await ClockCycles(dut.clk, 1)
    return int(dut.result.value)


@cocotb.test()
async def test_edge_codes(dut):
    """Codes at the ends and the major-carry transition convert exactly."""
    cocotb.start_soon(Clock(dut.clk, 100, units="ns").start())
    await reset(dut)
    for code in (0, 1, 2, 127, 128, 129, 254, 255):
        got = await convert(dut, code)
        assert got == code, f"vin_code={code} gave result={got}"
        assert dut.busy.value == 0, "busy still high after done"


@cocotb.test()
async def test_all_codes(dut):
    """Every one of the 256 codes converts exactly."""
    cocotb.start_soon(Clock(dut.clk, 100, units="ns").start())
    await reset(dut)
    for code in range(256):
        got = await convert(dut, code)
        assert got == code, f"vin_code={code} gave result={got}"


@cocotb.test()
async def test_continuous(dut):
    """CONT high converts back to back and tracks a changing input."""
    cocotb.start_soon(Clock(dut.clk, 100, units="ns").start())
    await reset(dut)
    dut.cont.value = 1
    for _ in range(10):
        code = random.randrange(256)
        dut.vin_code.value = code
        # wait for the conversion that sampled this code
        while True:
            await RisingEdge(dut.clk)
            if dut.sample.value == 1:
                break
        while True:
            await with_timeout(RisingEdge(dut.clk), CONVERSION_TIMEOUT_NS, "ns")
            if dut.done.value == 1:
                break
        await ClockCycles(dut.clk, 1)
        assert int(dut.result.value) == code
    dut.cont.value = 0


@cocotb.test()
async def test_reset_mid_conversion(dut):
    """Reset during a conversion returns to idle; the next conversion is clean.

    The tile is powered off whenever it is deselected, so every select is a
    cold start (see docs/design-notes.md). The logic must recover from reset
    at any point.
    """
    cocotb.start_soon(Clock(dut.clk, 100, units="ns").start())
    await reset(dut)
    dut.vin_code.value = 0xA5
    dut.start.value = 1
    await ClockCycles(dut.clk, 8)
    dut.rst_n.value = 0
    await ClockCycles(dut.clk, 2)
    assert dut.busy.value == 0
    assert int(dut.dac.value) == 0
    dut.start.value = 0
    dut.rst_n.value = 1
    await ClockCycles(dut.clk, 2)
    assert await convert(dut, 0x3C) == 0x3C


@cocotb.test()
async def test_conversion_length(dut):
    """sample is high for 4 clocks; done comes SAMPLE_CYCLES + 16 clocks after
    sample rises (21 clocks counting the idle clock that sees the start edge;
    back to back in CONT mode the period is 20 clocks)."""
    cocotb.start_soon(Clock(dut.clk, 100, units="ns").start())
    await reset(dut)
    dut.vin_code.value = 0x5A
    dut.start.value = 1
    while True:
        await RisingEdge(dut.clk)
        if dut.sample.value == 1:
            break
    dut.start.value = 0
    n_sample = 0
    n_total = 0
    while True:
        n_sample += int(dut.sample.value)
        n_total += 1
        await RisingEdge(dut.clk)
        if dut.done.value == 1:
            break
    assert n_sample == 4, f"sample high for {n_sample} clocks"
    # clocks from sample rising to done rising = SAMPLE_CYCLES + 16
    assert n_total == 20, f"conversion took {n_total} clocks after sample rose"


@cocotb.test()
async def test_wrapper_pin_map(dut):
    """sar_digital maps sar_logic onto the TT pins cycle for cycle."""
    cocotb.start_soon(Clock(dut.clk, 100, units="ns").start())
    await reset(dut)
    assert int(dut.uio_oe.value) == 0b0000_0011
    for code in (0x00, 0xFF, 0xA5, 0x3C):
        dut.vin_code.value = code
        dut.start.value = 1
        seen_done = False
        for cyc in range(40):
            await RisingEdge(dut.clk)
            if cyc == 2:
                dut.start.value = 0
            assert int(dut.uo_out.value) == int(dut.result.value)
            assert int(dut.uio_out.value) == (int(dut.done.value) << 1) | int(dut.busy.value)
            assert int(dut.uio_oe.value) == 0b0000_0011
            assert int(dut.d_sample.value) == int(dut.sample.value)
            assert int(dut.d_cmp_clk.value) == int(dut.cmp_clk.value)
            assert int(dut.d_dac.value) == int(dut.dac.value)
            seen_done |= dut.done.value == 1
        assert seen_done
        assert int(dut.uo_out.value) == code
