//=====================================================
// Testbench : tb_baud_rate_generator
//=====================================================

module tb_baud_rate_generator;

    reg  clk;
    reg  reset;
    wire tick;

    baud_rate_generator #(
        .CLK_FREQ  (50000000),
        .BAUD_RATE (115200)
    ) uut (
        .clk   (clk),
        .reset (reset),
        .tick  (tick)
    );

    always #10 clk = ~clk; // 50 MHz Clock

    initial begin
        $dumpfile("tb_baud_rate_generator.vcd");
        $dumpvars(0, tb_baud_rate_generator);
    end

    initial begin
        clk   = 0;
        reset = 1;
        #100;
        reset = 0;

        $display("[SIMULATION] Testing Baud Rate Generator...");
        $fflush();

        #50000; // Run simulation long enough to observe ticks

        $display("[SIMULATION] Baud Rate Generator Test Completed.");
        $fflush();
        $finish;
    end

endmodule
