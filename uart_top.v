//=====================================================
// Module      : uart_top
// Description : Top-level UART wrapper connecting the
//               baud tick generator, transmitter and
//               receiver into a single interface.
//=====================================================

module uart_top #(
    parameter CLK_FREQ  = 50000000,
    parameter BAUD_RATE = 9600
)(
    input  wire       clk,
    input  wire       reset,
    input  wire       tx_start,
    input  wire [7:0] tx_data_in,
    input  wire       rx_pin,
    output wire       tx_pin,
    output wire       tx_done,
    output wire       rx_done,
    output wire [7:0] rx_data_out
);

    wire tick;

    baud_rate_generator #(
        .CLK_FREQ  (CLK_FREQ),
        .BAUD_RATE (BAUD_RATE)
    ) baud_gen (
        .clk   (clk),
        .reset (reset),
        .tick  (tick)
    );

    uart_tx transmitter (
        .clk        (clk),
        .reset      (reset),
        .s_tick     (tick),
        .tx_start   (tx_start),
        .tx_data_in (tx_data_in),
        .tx         (tx_pin),
        .tx_done    (tx_done)
    );

    uart_rx receiver (
        .clk     (clk),
        .reset   (reset),
        .rx      (rx_pin),
        .s_tick  (tick),
        .rx_done (rx_done),
        .dout    (rx_data_out)
    );

endmodule
