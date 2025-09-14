# Verilog UART Comm Protocol

This is a complete Verilog implementation of a Universal Asynchronous Receiver/Transmitter (UART) core. It is designed to be a lightweight, synthesizable, and easy-to-use module for adding serial communication to any FPGA project.

The controller features separate transmitter and receiver modules, each with its own single-byte buffer to ensure reliable data handling.



## Features
- **Configurable Baud Rate:** The baud rate is set using a divisor parameter (`DVSR`).
- **Configurable Data Bits:** The number of data bits is configurable (`DBIT`, by default it is 8).
- **Standard Frame Format:** The communication frame consists of 1 start bit, 8 data bits, and 1 stop bit (8-N-1).
- **No Parity:** This implementation does not use a parity bit.
- **Buffered I/O:** Uses flag-based buffers for both transmit and receive paths to prevent data loss and simplify CPU/controller interfacing.

---

## Module Descriptions

The project is broken down into several modular components for clarity and reusability.

* **`uart.v` (Top Module)**
    Top level design that integrates all the sub-modules. It presents a simple interface for sending and receiving data.

* **`uart_tx.v` (Transmitter)**
    The core of the transmitter. This state machine takes a parallel byte of data and serializes it, adding the start and stop bits to create a valid UART frame.

* **`uart_rx.v` (Receiver)**
    The core of the receiver. This state machine listens for a start bit on the `rx` line, then samples the line at the correct time to reconstruct the parallel data byte. It performs 16x oversampling to reliably find the center of each bit.

* **`flag_buf.v` (Flagged Buffer)**
    A simple and crucial module. It acts as a 1-byte storage register with a status flag. It is used in two places:
    1.  **TX Buffer:** Holds the data to be sent until the `uart_tx` module is ready for it.
    2.  **RX Buffer:** Holds the data received from `uart_rx` until the user's logic is ready to read it.

* **`mod_m_counter.v` (Baud Rate Generator)**
    This is a modulo-M counter that generates a periodic "tick" pulse. This tick is used by the TX and RX modules to time their operations according to the desired baud rate.

---

## Baud Rate configuration

The baud rate is determined by the system clock frequency (`clk`) and the `DVSR` (divisor) parameter passed to the top `uart` module. The formula is:

**`Baud Rate = (System Clock Frequency) / DVSR`**

#### Example Calculation:
If FPGA board has a **50 MHz** system clock and you want a standard baud rate of **115200**:

* `DVSR = 50,000,000 / 115200`
* `DVSR ≈ 434`

Instantiate the `uart` module with `DVSR` set to `434`.

```verilog
uart #(.DVSR(434)) uart_inst (
    // ... port connections
);
```
**Note:** The default `DVSR` of `163` is for a 100MHz clock frequency. Always recalculate this value for your target system.

---

## Top-Level Port Descriptions

Here are the inputs and outputs for the main `uart.v` module.

| Port Name | Direction | Width | Description |
| :--- | :--- | :--- | :--- |
| `clk` | Input | 1-bit | System clock. |
| `reset` | Input | 1-bit | Active-high synchronous reset. |
| `rd_uart` | Input | 1-bit | A pulse on this line reads the data from the RX buffer and clears the `rx_flag`. |
| `wr_uart` | Input | 1-bit | A pulse on this line writes `w_data` into the TX buffer and sets the `tx_flag`. |
| `rx` | Input | 1-bit | The serial data input line from another device. |
| `w_data` | Input | 8-bit | The parallel data byte you want to transmit. |
| `tx_flag` | Output | 1-bit | **Transmit Busy Flag.** Goes high when data is being sent. Wait for it to be low before writing new data. |
| `rx_flag` | Output | 1-bit | **Receive Data Ready Flag.** Goes high when a new byte has been received and is ready to be read. |
| `tx` | Output | 1-bit | The serial data output line to another device. |
| `r_data` | Output | 8-bit | The parallel data byte that has been received. |

---

