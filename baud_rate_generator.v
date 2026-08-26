//=====================================================
// Module      : baud_rate_generator
// Description : Generates a 16x-oversampled baud tick
//               from the system clock, used by both
//               the UART transmitter and receiver.
//=====================================================

module baud_rate_generator #(
    parameter CLK_FREQ  = 50000000, // 50 MHz Clock
    parameter BAUD_RATE = 9600      // Target Baud Rate
)(
    input  wire clk,
    input  wire reset,
    output reg  tick
);

    localparam M = CLK_FREQ / (16 * BAUD_RATE);
    localparam N = $clog2(M);

    reg [N-1:0] count;

    always @(posedge clk or posedge reset) begin
        if (reset) begin
            count <= 0;
            tick  <= 1'b0;
        end else begin
            if (count == M - 1) begin
                count <= 0;
                tick  <= 1'b1;
            end else begin
                count <= count + 1'b1;
                tick  <= 1'b0;
            end
        end
    end

endmodule
