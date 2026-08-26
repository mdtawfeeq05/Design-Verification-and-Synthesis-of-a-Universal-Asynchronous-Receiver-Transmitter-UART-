//=====================================================
// Module      : uart_tx
// Description : UART transmitter FSM. Converts an 8-bit
//               parallel word into a serial frame:
//               start bit -> 8 data bits (LSB first) -> stop bit.
//               Uses 16x oversampled s_tick for bit timing.
//=====================================================

module uart_tx (
    input  wire       clk,
    input  wire       reset,
    input  wire       s_tick,      // 16x Baud tick
    input  wire       tx_start,
    input  wire [7:0] tx_data_in,
    output reg        tx,
    output reg        tx_done
);

    // FSM States
    localparam IDLE  = 2'b00,
               START = 2'b01,
               DATA  = 2'b10,
               STOP  = 2'b11;

    reg [1:0] state, next_state;
    reg [3:0] s_count; // Counts 16 ticks per bit
    reg [2:0] b_count; // Counts 8 data bits
    reg [7:0] b_reg;   // Stores data shift register

    always @(posedge clk or posedge reset) begin
        if (reset) begin
            state   <= IDLE;
            s_count <= 0;
            b_count <= 0;
            b_reg   <= 0;
            tx      <= 1'b1;
            tx_done <= 1'b0;
        end else begin
            tx_done <= 1'b0;
            case (state)
                IDLE: begin
                    tx <= 1'b1;
                    if (tx_start) begin
                        state   <= START;
                        s_count <= 0;
                        b_reg   <= tx_data_in;
                    end
                end

                START: begin
                    tx <= 1'b0; // Start bit = 0
                    if (s_tick) begin
                        if (s_count == 15) begin
                            state   <= DATA;
                            s_count <= 0;
                            b_count <= 0;
                        end else begin
                            s_count <= s_count + 1'b1;
                        end
                    end
                end

                DATA: begin
                    tx <= b_reg[0]; // Send LSB first
                    if (s_tick) begin
                        if (s_count == 15) begin
                            s_count <= 0;
                            b_reg   <= b_reg >> 1;
                            if (b_count == 7) begin
                                state <= STOP;
                            end else begin
                                b_count <= b_count + 1'b1;
                            end
                        end else begin
                            s_count <= s_count + 1'b1;
                        end
                    end
                end

                STOP: begin
                    tx <= 1'b1; // Stop bit = 1
                    if (s_tick) begin
                        if (s_count == 15) begin
                            state   <= IDLE;
                            tx_done <= 1'b1;
                        end else begin
                            s_count <= s_count + 1'b1;
                        end
                    end
                end
            endcase
        end
    end

endmodule
