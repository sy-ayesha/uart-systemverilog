# UART Transmitter & Receiver — SystemVerilog 📡

**VLSI Complex Engineering Project (CEP) | EL-408 | NED University of Engineering and Technology**  
Course Instructor: Ms. Mariam Jamshaid

---

## 📌 Project Title
**UART Transmitter and Receiver using SystemVerilog**

---

## 📖 Overview

A complete **UART (Universal Asynchronous Receiver and Transmitter)** communication system implemented in SystemVerilog. The design includes a baud rate generator, transmitter, receiver, top-level integration, and a comprehensive testbench — all verified in **ModelSim**.

The system converts 8-bit parallel data into serial UART frames and reconstructs them at the receiver, achieving reliable asynchronous communication at **115200 baud**.

---

## ⚙️ Features

- ✅ Full UART frame: Start bit | 8 data bits (LSB first) | Stop bit
- ✅ Parameterized baud rate generator (50 MHz clock, 115200 baud, 16× oversampling)
- ✅ FSM-based transmitter and receiver
- ✅ Framing error detection (`error_flag`)
- ✅ Loopback test for full-duplex verification
- ✅ Multiple test scenarios: normal, multi-byte, framing error, reset

---

## 🗂️ File Structure

```
uart-systemverilog/
│
├── baud_gen.sv        # Baud rate generator (sample_tick, bit_tick, mid_sample)
├── uart_tx.sv         # UART Transmitter FSM
├── uart_rx.sv         # UART Receiver FSM with error detection
├── uart_top.sv        # Top-level integration with loopback mux
├── tb_uart.sv         # Comprehensive testbench
└── README.md
```

---

## 🔌 Block Diagram

```
clk ────┐
resetn ─┤   ┌─────────────────────────────────────┐
        └──►│           uart_top                  │
            │                                     │
data_in ───►│  baud_gen → sample_tick             │
tx_start ──►│           → bit_tick    uart_tx ───►│──► tx_serial_out
            │           → mid_sample              │
            │                         uart_rx ◄──│◄── rx_serial_in
            │                                ───►│──► rx_data, rx_done
            └─────────────────────────────────────┘
```

---

## 📊 Design Parameters

| Parameter        | Value       |
|-----------------|-------------|
| System Clock    | 50 MHz      |
| Baud Rate       | 115,200 bps |
| Oversampling    | 16×         |
| Data Width      | 8 bits      |
| Start Bit       | 1 (logic 0) |
| Stop Bit        | 1 (logic 1) |

---

## 🔄 FSM States

**Transmitter:** `IDLE → START → DATA → STOP → IDLE`

**Receiver:** `R_IDLE → R_START → R_DATA → R_STOP → R_IDLE`

---

## 🧪 Test Scenarios

1. **Normal Transmission** — Single byte TX/RX with data match verification
2. **Multi-byte Transmission** — 5 bytes back-to-back (0x55, 0xA5, 0xF0, 0x00, 0xFF)
3. **Framing Error Test** — Bad stop bit triggers `error_flag`
4. **Reset Test** — System initializes cleanly after reset deassertion

---

## 📈 Simulation Results

Measured baud rate from ModelSim waveform: **~115,980 bps** (target: 115,200 bps) ✅

Waveforms confirm:
- Correct UART frame structure on `tx_serial_out`
- `rx_data` matches `tx_data` in all normal test cases
- `error_flag` asserts only on intentional framing error
- Full-duplex loopback operation verified

---

## 👥 Group Members

| Name             | Roll No   |
|------------------|-----------|
| Syeda Ayesha Ali | EL-22008  |
| Faraz Malik Awan | EL-22049  |
| Zukhruf Khan     | EL-22059  |
| Tamseela Hussain | EL-22062  |

---

## 🏷️ Topics
`systemverilog` `uart` `vlsi` `digital-design` `fpga` `modelsim` `serial-communication` `fsm` `neduet`
