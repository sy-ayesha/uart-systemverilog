// uart_rx.sv
// ============================================================
// UART Receiver Module
// UART CEP — VLSI (EL-408)
// NED University of Engineering and Technology
// ============================================================
// Detects start bit, samples 8 data bits, validates stop bit
// Raises error_flag on framing error (stop bit != 1)
`timescale 1ns/1ps

module uart_rx #(
    parameter integer DATA_WIDTH = 8,
    parameter integer OVERSAMPLE = 16
)(
    input  logic                   clk,
    input  logic                   resetn,
    input  logic                   rx_serial_in,
    input  logic                   sample_tick,
    input  logic                   mid_sample,
    output logic [DATA_WIDTH-1:0]  rx_data,
    output logic                   rx_done,
    output logic                   error_flag,
    output logic                   rx_busy
);

    typedef enum logic [1:0] {R_IDLE, R_START, R_DATA, R_STOP} rstate_t;
    rstate_t state;
    logic rx_sync_0, rx_sync_1;
    integer bit_idx;
    logic [DATA_WIDTH-1:0] shift_reg;

    // synchronize input
    always_ff @(posedge clk or negedge resetn) begin
        if (!resetn) begin
            rx_sync_0 <= 1;
            rx_sync_1 <= 1;
        end else begin
            rx_sync_0 <= rx_serial_in;
            rx_sync_1 <= rx_sync_0;
        end
    end

    always_ff @(posedge clk or negedge resetn) begin
        if (!resetn) begin
            state      <= R_IDLE;
            rx_done    <= 0;
            error_flag <= 0;
            rx_data    <= '0;
            shift_reg  <= '0;
            bit_idx    <= 0;
            rx_busy    <= 0;
        end else begin
            rx_done <= 0;
            case (state)
                R_IDLE: begin
                    rx_busy <= 0;
                    // detect falling edge (start bit)
                    if (rx_sync_1 == 0 && rx_sync_0 == 0) begin
                        state   <= R_START;
                        rx_busy <= 1;
                    end
                end

                R_START: begin
                    // wait for mid-sample pulse to confirm start bit
                    if (mid_sample) begin
                        if (rx_sync_1 == 0) begin
                            bit_idx   <= 0;
                            shift_reg <= '0;
                            state     <= R_DATA;
                        end else begin
                            state   <= R_IDLE; // false start
                            rx_busy <= 0;
                        end
                    end
                end

                R_DATA: begin
                    // sample each data bit at mid-sample
                    if (mid_sample) begin
                        shift_reg[bit_idx] <= rx_sync_1;
                        bit_idx            <= bit_idx + 1;
                        if (bit_idx == DATA_WIDTH-1) state <= R_STOP;
                    end
                end

                R_STOP: begin
                    if (mid_sample) begin
                        // sample stop bit
                        rx_data    <= shift_reg;
                        rx_done    <= 1;
                        error_flag <= (rx_sync_1 == 1) ? 0 : 1; // framing error if stop != 1
                        state      <= R_IDLE;
                        rx_busy    <= 0;
                    end
                end

                default: state <= R_IDLE;
            endcase
        end
    end

endmodule
