module uart_tx(
    input clk, rst, start,
    input [7:0] data_in,
    output reg tx,
    output reg done
);

reg [3:0] state;
reg [7:0] data;
reg [2:0] bit_index;
reg [3:0] clk_count;

parameter IDLE=0, START=1, DATA=2, STOP=3;

always @(posedge clk or posedge rst) begin
    if(rst) begin
        state <= IDLE;
        tx <= 1;
        done <= 0;
        bit_index <= 0;
        clk_count <= 0;
    end else begin
        case(state)

        IDLE: begin
            tx <= 1;
            done <= 0;
            if(start) begin
                data <= data_in;
                state <= START;
                clk_count <= 0;
            end
        end

        START: begin
            tx <= 0;
            clk_count <= clk_count + 1;
            if(clk_count == 9) begin
                clk_count <= 0;
                state <= DATA;
                bit_index <= 0;
            end
        end

        DATA: begin
            tx <= data[bit_index];
            clk_count <= clk_count + 1;

            if(clk_count == 9) begin
                clk_count <= 0;
                bit_index <= bit_index + 1;

                if(bit_index == 7)
                    state <= STOP;
            end
        end

        STOP: begin
            tx <= 1;
            clk_count <= clk_count + 1;

            if(clk_count == 9) begin
                done <= 1;
                state <= IDLE;
            end
        end

        endcase
    end
end

endmodule