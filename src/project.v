/*
 * Copyright (c) 2024 Your Name
 * SPDX-License-Identifier: Apache-2.0
 */

`default_nettype none

module tt_um_Mounakishor (
    input  wire [7:0] ui_in,
    output wire [7:0] uo_out,
    input  wire [7:0] uio_in,
    output wire [7:0] uio_out,
    output wire [7:0] uio_oe,
    input  wire       ena,
    input  wire       clk,
    input  wire       rst_n
);

    // Default Tiny Tapeout clock assumption: 10 MHz.
    // Change this value if your configured clock is different.
    parameter integer CLK_HZ = 10000000;

    // One-second counter
    reg [31:0] clk_div_count;

    // Display scanning counter
    localparam integer SCAN_DIV =
        (CLK_HZ >= 6000) ? CLK_HZ / 6000 : 1;

    reg [31:0] scan_count;
    reg [2:0] scan_sel;

    // BCD time counters
    reg [3:0] sec_ones;
    reg [3:0] sec_tens;

    reg [3:0] min_ones;
    reg [3:0] min_tens;

    reg [3:0] hour_ones;
    reg [3:0] hour_tens;

    // Display signals
    reg [3:0] bcd_digit;
    reg [2:0] digit_sel;

    // Unused bidirectional pins
    assign uio_out = 8'b00000000;
    assign uio_oe  = 8'b00000000;

    // Main clock and time counter
    always @(posedge clk or negedge rst_n) begin

        if (!rst_n) begin

            clk_div_count <= 0;

            sec_ones <= 0;
            sec_tens <= 0;

            min_ones <= 0;
            min_tens <= 0;

            hour_ones <= 2;
            hour_tens <= 1;

        end
        else begin

            if (clk_div_count == CLK_HZ - 1) begin

                clk_div_count <= 0;

                // Seconds counter: 00 to 59
                if (sec_ones == 9) begin

                    sec_ones <= 0;

                    if (sec_tens == 5) begin

                        sec_tens <= 0;

                        // Minutes counter: 00 to 59
                        if (min_ones == 9) begin

                            min_ones <= 0;

                            if (min_tens == 5) begin

                                min_tens <= 0;

                                // Hours counter: 01 to 12
                                if (hour_tens == 1 &&
                                    hour_ones == 2) begin

                                    hour_tens <= 0;
                                    hour_ones <= 1;

                                end
                                else if (hour_ones == 9) begin

                                    hour_ones <= 0;
                                    hour_tens <= 1;

                                end
                                else begin

                                    hour_ones <= hour_ones + 1;

                                end

                            end
                            else begin

                                min_tens <= min_tens + 1;

                            end

                        end
                        else begin

                            min_ones <= min_ones + 1;

                        end

                    end
                    else begin

                        sec_tens <= sec_tens + 1;

                    end

                end
                else begin

                    sec_ones <= sec_ones + 1;

                end

            end
            else begin

                clk_div_count <= clk_div_count + 1;

            end

        end

    end

    // Display refresh counter
    always @(posedge clk or negedge rst_n) begin

        if (!rst_n) begin

            scan_count <= 0;
            scan_sel <= 0;

        end
        else begin

            if (scan_count == SCAN_DIV - 1) begin

                scan_count <= 0;

                if (scan_sel == 5)
                    scan_sel <= 0;
                else
                    scan_sel <= scan_sel + 1;

            end
            else begin

                scan_count <= scan_count + 1;

            end

        end

    end

    // Six-digit BCD multiplexer
    always @(*) begin

        digit_sel = scan_sel;
        bcd_digit = 0;

        case (scan_sel)

            3'd0: bcd_digit = sec_ones;
            3'd1: bcd_digit = sec_tens;

            3'd2: bcd_digit = min_ones;
            3'd3: bcd_digit = min_tens;

            3'd4: bcd_digit = hour_ones;
            3'd5: bcd_digit = hour_tens;

            default: bcd_digit = 0;

        endcase

    end

    // Output format:
    // [7]   = Valid
    // [6:4] = Digit select
    // [3:0] = BCD digit

    assign uo_out = {
        1'b1,
        digit_sel,
        bcd_digit
    };

endmodule

`default_nettype wire
