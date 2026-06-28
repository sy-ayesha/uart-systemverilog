// tb_uart.sv
// ============================================================
// Testbench — UART System
// UART CEP — VLSI (EL-408)
// NED University of Engineering and Technology
// Simulated in ModelSim
// ============================================================
`timescale 1ns/1ps

module tb_uart;
    // parameters
    localparam CLK_FREQ  = 50_000_000;
    localparam BAUD      = 115200;
    localparam OVERSAMPLE = 16;
    localparam DATA_WIDTH = 8;

    // signals
    logic clk;
    logic resetn;
    logic tx_start;
    logic [DATA_WIDTH-1:0] tx_data;
    logic tx_busy, tx_done;
    logic tx_serial_out;

    logic rx_serial_external;
    logic loopback_enable;
    logic [DATA_WIDTH-1:0] rx_data;
    logic rx_done;
    logic rx_error, rx_busy;

    // instantiate top
    uart_top #(
        .CLK_FREQ_HZ(CLK_FREQ),
        .BAUD(BAUD),
        .OVERSAMPLE(OVERSAMPLE),
        .DATA_WIDTH(DATA_WIDTH)
    ) dut (
        .clk(clk),
        .resetn(resetn),
        .tx_start(tx_start),
        .tx_data_in(tx_data),
        .tx_busy(tx_busy),
        .tx_done(tx_done),
        .tx_serial_out(tx_serial_out),
        .rx_serial_external(rx_serial_external),
        .loopback_enable(loopback_enable),
        .rx_data(rx_data),
        .rx_done(rx_done),
        .rx_error(rx_error),
        .rx_busy(rx_busy)
    );

    // clock (50 MHz)
    initial begin
        clk = 0;
        forever #10 clk = ~clk; // 20 ns period
    end

    // test sequence
    initial begin
        $dumpfile("tb_uart.vcd");
        $dumpvars(0, tb_uart);

        // init
        resetn             = 0;
        tx_start           = 0;
        tx_data            = 8'h00;
        rx_serial_external = 1; // idle high
        loopback_enable    = 1;
        #200;
        @(posedge clk);
        resetn = 1;
        #200;

        // send some bytes using loopback
        send_byte(8'h55);
        send_byte(8'hA5);
        send_byte(8'hF0);
        send_byte(8'h00);
        send_byte(8'hFF);

        // test framing error by manually driving rx_serial_external
        loopback_enable = 0;
        #500;
        $display("Injecting framing error frame...");
        bitbang_frame(8'h3C, 1); // good frame
        #2000;
        bitbang_frame(8'h3C, 0); // bad stop bit (0) -> framing error expected
        wait (rx_done == 1);
        #200;

        $display("All tests done.");
        #1000;
        $finish;
    end

    // send_byte task
    task send_byte(input logic [7:0] b);
        begin
            @(posedge clk);
            tx_data  <= b;
            tx_start <= 1;
            @(posedge clk);
            tx_start <= 0;
            wait (tx_done == 1);
            wait (rx_done == 1);
            @(posedge clk);
            if (rx_data !== b)
                $display("ERROR: expected 0x%0h got 0x%0h", b, rx_data);
            else
                $display("OK: 0x%0h received correctly", b);
            #200;
        end
    endtask

    // bitbang_frame task: approximate bit timing using real ns
    task bitbang_frame(input logic [7:0] data, input logic good_stop);
        real bit_time_ns;
        integer j;
        begin
            bit_time_ns = 1e9 / BAUD;
            // start bit
            rx_serial_external <= 0;
            #(bit_time_ns);
            // data bits LSB-first
            for (j=0; j<8; j=j+1) begin
                rx_serial_external <= data[j];
                #(bit_time_ns);
            end
            // stop bit (force 0 to create framing error)
            rx_serial_external <= (good_stop ? 1'b1 : 1'b0);
            #(bit_time_ns);
            rx_serial_external <= 1;
            #(bit_time_ns * 2.0);
        end
    endtask

endmodule
