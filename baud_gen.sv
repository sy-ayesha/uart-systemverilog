// baud_gen.sv
// ============================================================
// Baud Rate Generator Module
// UART CEP — VLSI (EL-408)
// NED University of Engineering and Technology
// ============================================================
`timescale 1ns/1ps

module baud_gen #(
    parameter integer CLK_FREQ_HZ = 50_000_000, // system clock
    parameter integer BAUD        = 115200,
    parameter integer OVERSAMPLE  = 16
)(
    input  logic clk,
    input  logic resetn,          // active-low reset
    output logic sample_tick,     // pulse at OVERSAMPLE * BAUD
    output logic bit_tick,        // pulse at BAUD
    output logic mid_sample       // pulse at middle of bit (for sampling)
);

    // integer divider: how many clk cycles per oversample tick
    localparam integer DIV = (CLK_FREQ_HZ + (BAUD*OVERSAMPLE)/2) / (BAUD*OVERSAMPLE);
    integer clk_cnt;
    integer samp_cnt;

    // produce sample_tick at oversample frequency
    always_ff @(posedge clk or negedge resetn) begin
        if (!resetn) begin
            clk_cnt     <= 0;
            sample_tick <= 0;
        end else begin
            if (clk_cnt >= DIV-1) begin
                clk_cnt     <= 0;
                sample_tick <= 1;
            end else begin
                clk_cnt     <= clk_cnt + 1;
                sample_tick <= 0;
            end
        end
    end

    // create bit_tick and mid_sample using sample_tick
    always_ff @(posedge clk or negedge resetn) begin
        if (!resetn) begin
            samp_cnt   <= 0;
            bit_tick   <= 0;
            mid_sample <= 0;
        end else begin
            bit_tick   <= 0;
            mid_sample <= 0;
            if (sample_tick) begin
                if (samp_cnt == OVERSAMPLE-1) begin
                    samp_cnt <= 0;
                    bit_tick <= 1;
                end else begin
                    samp_cnt <= samp_cnt + 1;
                end
                if (samp_cnt == (OVERSAMPLE/2 - 1)) begin
                    mid_sample <= 1;
                end
            end
        end
    end

endmodule
