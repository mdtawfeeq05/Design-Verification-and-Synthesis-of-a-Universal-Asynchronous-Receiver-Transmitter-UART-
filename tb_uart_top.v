//=====================================================
// Testbench : tb_uart_top
// Description : Loopback test — ties tx_pin to rx_pin
//               and checks that each byte sent is
//               received back correctly.
//=====================================================

module tb_uart_top;

    reg        clk;
    reg        reset;
    reg        tx_start;
    reg  [7:0] tx_data_in;
    wire       tx_pin;
    wire       tx_done;
    wire       rx_done;
    wire [7:0] rx_data_out;

    integer test_num    = 0;
    integer pass_count  = 0;
    integer fail_count  = 0;

    uart_top #(
        .CLK_FREQ  (50000000),
        .BAUD_RATE (9600)
    ) uut (
        .clk         (clk),
        .reset       (reset),
        .tx_start    (tx_start),
        .tx_data_in  (tx_data_in),
        .rx_pin      (tx_pin),   // loopback: RX tied to TX
        .tx_pin      (tx_pin),
        .tx_done     (tx_done),
        .rx_done     (rx_done),
        .rx_data_out (rx_data_out)
    );

    always #10 clk = ~clk;

    initial begin
        $dumpfile("tb_uart_top.vcd");
        $dumpvars(0, tb_uart_top);
    end

    // Watchdog
    initial begin
        #20000000;
        $display("\n[ERROR] Watchdog Timeout Triggered!");
        $fflush();
        $finish;
    end

    task send_and_check(input [7:0] data_to_send);
        begin
            test_num = test_num + 1;
            $display("[TEST %0d] Transmitting Data: 0x%h", test_num, data_to_send);
            $fflush();

            @(posedge clk);
            tx_data_in = data_to_send;
            tx_start   = 1'b1;
            @(posedge clk);
            tx_start = 1'b0;

            @(posedge rx_done);
            if (rx_data_out === data_to_send) begin
                $display("  --> [PASS] Sent: 0x%h | Received: 0x%h", data_to_send, rx_data_out);
                pass_count = pass_count + 1;
            end else begin
                $display("  --> [FAIL] Sent: 0x%h | Received: 0x%h", data_to_send, rx_data_out);
                fail_count = fail_count + 1;
            end
            $fflush();
            #110000;
        end
    endtask

    initial begin
        clk        = 0;
        reset      = 1;
        tx_start   = 0;
        tx_data_in = 8'h00;
        #100;
        reset = 0;
        #100;

        $display("STARTING UART LOOPBACK TEST SUITE");

        // 1. Alternating bit patterns
        send_and_check(8'hA5); // 10100101
        send_and_check(8'h55); // 01010101
        send_and_check(8'h3C); // 00111100

        // 2. Continuous line states
        send_and_check(8'h00); // 00000000
        send_and_check(8'hFF); // 11111111

        // 3. Single-bit endianness checks
        send_and_check(8'h01); // LSB high
        send_and_check(8'h80); // MSB high

        $display("TEST SUMMARY: Total: %0d | Passed: %0d | Failed: %0d",
                  test_num, pass_count, fail_count);
        $fflush();
        $finish;
    end

endmodule
