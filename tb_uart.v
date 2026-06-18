module tb_uart;

// Clock
reg clk = 0;
always #5 clk = ~clk;

// Inputs
reg rst;
reg start;
reg [7:0] data_in;

// Outputs
wire [7:0] data_out;
wire tx_done, rx_done;

// Instantiate DUT
uart_top uut (
    .clk(clk),
    .rst(rst),
    .start(start),
    .data_in(data_in),
    .data_out(data_out),
    .tx_done(tx_done),
    .rx_done(rx_done)
);

initial begin
    $dumpfile("uart.vcd");
    $dumpvars(0, tb_uart);

    // Initial values
    rst = 1;
    start = 0;
    data_in = 8'b00000000;

    #20;
    rst = 0;

    #20;
    data_in = 8'b11001100;  // CC
    start = 1;

    #10;
    start = 0;

    // Give enough time for TX + RX
    #2000;

    $finish;
end

endmodule