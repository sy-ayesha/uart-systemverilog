// uart_tx.sv
// ============================================================
// UART Transmitter Module
// UART CEP — VLSI (EL-408)
// NED University of Engineering and Technology
// ============================================================
// Converts 8-bit parallel data to serial UART frame
// Frame: Start(0) | 8 data bits LSB-first | Stop(1)
`timescale 1ns/1ps

module uart_tx #(
    parameter integer DATA_WIDTH = 8
)(
    input  logic                   clk,
    input  logic                   resetn,
    input  logic                   tx_start,           // pulse to start transmission
    input  logic [DATA_WIDTH-1:0]  data_in,
    input  logic                   bit_tick,           // from baud_gen: one per bit time
    output logic                   tx_serial_out,
    output logic                   tx_busy,
    output logic                   tx_done
);

    typedef enum logic [1:0] {IDLE, START, DATA, STOP} state_t;
    state_t state;
    logic [DATA_WIDTH-1:0] shift_reg;
    integer bit_idx;

    always_ff @(posedge clk or negedge resetn) begin
        if (!resetn) begin
            state          <= IDLE;
            tx_serial_out  <= 1;
            tx_busy        <= 0;
            tx_done        <= 0;
            shift_reg      <= '0;
            bit_idx        <= 0;
        end else begin
            tx_done <= 0;
            case (state)
                IDLE: begin
                    tx_serial_out <= 1;
                    tx_busy       <= 0;
                    if (tx_start) begin
                        shift_reg <= data_in;
                        bit_idx   <= 0;
                        state     <= START;
                        tx_busy   <= 1;
                    end
                end

                START: begin
                    tx_serial_out <= 0; // start bit
                    if (bit_tick) state <= DATA;
                end

                DATA: begin
                    tx_serial_out <= shift_reg[0]; // LSB first
                    if (bit_tick) begin
                        shift_reg <= {1'b0, shift_reg[DATA_WIDTH-1:1]};
                        if (bit_idx == DATA_WIDTH-1) begin
                            state <= STOP;
                        end
                        bit_idx <= bit_idx + 1;
                    end
                end

                STOP: begin
                    tx_serial_out <= 1; // stop bit
                    if (bit_tick) begin
                        tx_done <= 1;
                        tx_busy <= 0;
                        state   <= IDLE;
                    end
                end

                default: state <= IDLE;
            endcase
        end
    end

endmodule
