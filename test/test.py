# SPDX-FileCopyrightText: © 2024 Tiny Tapeout
# SPDX-License-Identifier: Apache-2.0

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import ClockCycles, Timer


@cocotb.test()
async def test_project(dut):

    dut._log.info("Starting 12-hour Digital Clock Test")

    # RTL clock frequency: 10 MHz (100 ns period)
    clock = Clock(dut.clk, 100, unit="ns")
    cocotb.start_soon(clock.start())

    # Reset
    dut.ena.value = 1
    dut.ui_in.value = 0
    dut.uio_in.value = 0
    dut.rst_n.value = 0

    await ClockCycles(dut.clk, 10)

    dut.rst_n.value = 1
    await Timer(1, unit="ns")

    dut._log.info("Checking initial clock display: 12:00:00")

    # Expected BCD digits:
    # scan_sel 0 = Seconds ones
    # scan_sel 1 = Seconds tens
    # scan_sel 2 = Minutes ones
    # scan_sel 3 = Minutes tens
    # scan_sel 4 = Hours ones
    # scan_sel 5 = Hours tens

    expected_digits = [0, 0, 0, 0, 2, 1]

    for digit in range(6):

        # Wait until the required digit is selected
        for _ in range(1700):

            value = int(dut.uo_out.value)

            valid = (value >> 7) & 1
            select = (value >> 4) & 0x7
            bcd = value & 0xF

            if select == digit:
                break

            await ClockCycles(dut.clk, 1)
            await Timer(1, unit="ns")

        else:
            assert False, f"Digit selection {digit} not found"

        assert valid == 1, "Output valid signal is LOW"

        assert bcd == expected_digits[digit], (
            f"Digit {digit}: Expected {expected_digits[digit]}, "
            f"Got {bcd}"
        )

        dut._log.info(
            f"Digit {digit}: BCD = {bcd}, PASS"
        )

        # Wait for the next digit selection
        if digit < 5:
            for _ in range(1700):

                await ClockCycles(dut.clk, 1)
                await Timer(1, unit="ns")

                value = int(dut.uo_out.value)
                next_select = (value >> 4) & 0x7

                if next_select != digit:
                    break
            else:
                assert False, "Display scan did not advance"

    dut._log.info("12-hour Digital Clock reset test PASSED")
