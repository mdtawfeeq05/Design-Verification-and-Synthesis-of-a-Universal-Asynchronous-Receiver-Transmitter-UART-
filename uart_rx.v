//=====================================================
// Module      : uart_rx
// Description : UART receiver FSM. Detects the start bit
//               on the RX line, samples 8 data bits at
//               the midpoint of each bit period (16x
//               oversampling), and reconstructs the byte.
//=====================================================

module uart_rx (
    input  wire       clk,
    input  wire       reset,
    input  wire       rx,
    input  wire       s_tick,
    output reg        rx_done,
    output reg [7:0]  dout
);

    localparam IDLE  = 3'b000,
               START = 3'b001,
               DATA  = 3'b010,
               STOP  = 3'b011,
               DONE  = 3'b100;

    reg [2:0] state;
    reg [3:0] s_count;
    reg [2:0] b_count;
    reg [7:0] b_reg;

    always @(posedge clk or posedge reset) begin
        if (reset) begin
            state   <= IDLE;
            s_count <= 0;
            b_count <= 0;
            b_reg   <= 0;
            dout    <= 0;
            rx_done <= 1'b0;
        end else begin
            rx_done <= 1'b0; // Default pulse de-assertion
            case (state)
                IDLE: begin
                    if (~rx) begin // Falling edge detection (Start bit)
                        state   <= START;
                        s_count <= 0;
                    end
                end

                START: begin
                    if (s_tick) begin
                        if (s_count == 7) begin // Center of start bit
                            state   <= DATA;
                            s_count <= 0;
                            b_count <= 0;
                        end else begin
                            s_count <= s_count + 1'b1;
                        end
                    end
                end

                DATA: begin
                    if (s_tick) begin
                        if (s_count == 15) begin // Center of data bit
                            s_count <= 0;
                            b_reg   <= {rx, b_reg[7:1]}; // Shift LSB first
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
                    if (s_tick) begin
                        if (s_count == 15) begin
                            state <= DONE;
                            dout  <= b_reg;
                        end else begin
                            s_count <= s_count + 1'b1;
                        end
                    end
                end

                DONE: begin
                    rx_done <= 1'b1;
                    state   <= IDLE;
                end

                default: state <= IDLE;
            endcase
        end
    end

endmodule
