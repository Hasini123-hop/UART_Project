module uart_rx(
    input clk,
    input rst,
    input rx,
    output reg [7:0] data_out,
    output reg done
);

reg [3:0] state;
reg [3:0] clk_count;
reg [2:0] bit_index;
reg [7:0] data;

parameter IDLE=0, START=1, DATA=2, STOP=3;

always @(posedge clk or posedge rst) begin
    if (rst) begin
        state <= IDLE;
        clk_count <= 0;
        bit_index <= 0;
        data <= 0;
        data_out <= 0;
        done <= 0;
    end else begin
        case(state)

        // Wait for start bit
        IDLE: begin
            done <= 0;
            if (rx == 0) begin
                state <= START;
                clk_count <= 0;
            end
        end

        // Wait half bit (align center)
        START: begin
            clk_count <= clk_count + 1;
            if (clk_count == 5) begin
                clk_count <= 0;
                bit_index <= 0;
                state <= DATA;
            end
        end

        // Read bits every 10 clocks
        DATA: begin
            clk_count <= clk_count + 1;

            if (clk_count == 9) begin
                clk_count <= 0;
                data[bit_index] <= rx;
                bit_index <= bit_index + 1;

                if (bit_index == 7)
                    state <= STOP;
            end
        end

        // Stop bit
        STOP: begin
            clk_count <= clk_count + 1;

            if (clk_count == 9) begin
                data_out <= data;
                done <= 1;
                state <= IDLE;
            end
        end

        endcase
    end
end

endmodule