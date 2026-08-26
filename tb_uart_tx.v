//=====================================================
// Testbench : tb_uart_tx
//=====================================================

module tb_uart_tx;

    reg        clk;
    reg        reset;
    reg        tx_start;
    reg  [7:0] tx_data_in;
    wire       tick;
    wire       tx;
    wire       tx_done;

    baud_rate_generator #(
        .CLK_FREQ  (50000000),
        .BAUD_RATE (115200)
    ) baud_gen (
        .clk   (clk),
        .reset (reset),
        .tick  (tick)
    );

    uart_tx uut (
        .clk        (clk),
        .reset      (reset),
        .s_tick     (tick),
        .tx_start   (tx_start),
        .tx_data_in (tx_data_in),
        .tx         (tx),
        .tx_done    (tx_done)
    );

    always #10 clk = ~clk;

    initial begin
        $dumpfile("tb_uart_tx.vcd");
        $dumpvars(0, tb_uart_tx);
    end

    initial begin
        clk        = 0;
        reset      = 1;
        tx_start   = 0;
        tx_data_in = 8'h00;
        #100;
        reset = 0;
        #100;

        $display("[SIMULATION] Sending 0xAB over TX...");
        $fflush();

        tx_data_in = 8'hAB;
        tx_start   = 1;
        #20;
        tx_start = 0;

        @(posedge tx_done);
        $display("[SIMULATION] TX Frame Successfully Sent!");
        $fflush();

        #1000;
        $finish;
    end

endmodule
