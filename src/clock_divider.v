// Parameterizable clock divider
module clock_divider #(parameter DIVISOR = 8)(
    input clk_in,
    input rst,
    output reg clk_out
);
    reg [$clog2(DIVISOR)-1:0] counter = 0;
    always @(posedge clk_in or posedge rst) begin
        if (rst) begin
            counter <= 0;
            clk_out <= 0;
        end else if (counter == DIVISOR-1) begin
            counter <= 0;
            clk_out <= ~clk_out;
        end else begin
            counter <= counter + 1;
        end
    end
endmodule

