// uart_top.sv
// ============================================================
// UART Top-Level Integration Module
// UART CEP — VLSI (EL-408)
// NED University of Engineering and Technology
// ============================================================
// Connects baud_gen, uart_tx, and uart_rx
// Supports loopback mode for full-duplex verification
`timescale 1ns/1ps

module uart_top #(
    parameter integer CLK_FREQ_HZ = 50_000_000,
    parameter integer BAUD        = 115200,
    parameter integer OVERSAMPLE  = 16,
    parameter integer DATA_WIDTH  = 8
)(
    input  logic                   clk,
    input  logic                   resetn,

    // TX interface
    input  logic                   tx_start,
    input  logic [DATA_WIDTH-1:0]  tx_data_in,
    output logic                   tx_busy,
    output logic                   tx_done,
    output logic                   tx_serial_out,

    // RX interface
    input  logic                   rx_serial_external,
    input  logic                   loopback_enable,   // 1 => internal loopback (tx->rx)
    output logic [DATA_WIDTH-1:0]  rx_data,
    output logic                   rx_done,
    output logic                   rx_error,
    output logic                   rx_busy
);

    logic sample_tick, bit_tick, mid_sample;
    logic rx_line;

    // baud generator
    baud_gen #(
        .CLK_FREQ_HZ(CLK_FREQ_HZ),
        .BAUD(BAUD),
        .OVERSAMPLE(OVERSAMPLE)
    ) bg (
        .clk(clk),
        .resetn(resetn),
        .sample_tick(sample_tick),
        .bit_tick(bit_tick),
        .mid_sample(mid_sample)
    );

    // transmitter
    uart_tx #(
        .DATA_WIDTH(DATA_WIDTH)
    ) txu (
        .clk(clk),
        .resetn(resetn),
        .tx_start(tx_start),
        .data_in(tx_data_in),
        .bit_tick(bit_tick),
        .tx_serial_out(tx_serial_out),
        .tx_busy(tx_busy),
        .tx_done(tx_done)
    );

    // loopback mux
    assign rx_line = loopback_enable ? tx_serial_out : rx_serial_external;

    // receiver
    uart_rx #(
        .DATA_WIDTH(DATA_WIDTH),
        .OVERSAMPLE(OVERSAMPLE)
    ) rxu (
        .clk(clk),
        .resetn(resetn),
        .rx_serial_in(rx_line),
        .sample_tick(sample_tick),
        .mid_sample(mid_sample),
        .rx_data(rx_data),
        .rx_done(rx_done),
        .error_flag(rx_error),
        .rx_busy(rx_busy)
    );

endmodule
