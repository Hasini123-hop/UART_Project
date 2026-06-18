module uart_top(
    input clk, rst, start,
    input [7:0] data_in,
    output [7:0] data_out,
    output tx_done, rx_done
);

wire tx_line;

uart_tx tx1(clk, rst, start, data_in, tx_line, tx_done);
uart_rx rx1(clk, rst, tx_line, data_out, rx_done);

endmodule