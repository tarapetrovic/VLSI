module clk_div #(
    parameter DIVISOR = 50_000_000  // Default divisor value is 2
)(
    input clk, // Input clock
    input rst_n, // Active low reset
    output reg out // Divided output clock
);

    reg [31:0] counter;    // 32-bit counter to track the clock cycles

    // Always block to divide the clock
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            counter <= 0;
            out <= 0;
        end else begin
            if (counter == (DIVISOR - 1)) begin
                out <= ~out;  // Toggle the output clock
                counter <= 0;         // Reset counter
            end else begin
                counter <= counter + 1;  // Increment counter
            end
        end
    end

endmodule