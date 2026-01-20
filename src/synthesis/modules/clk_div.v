// module clk_div #(
//     parameter DIVISOR = 50_000_000
// )(
//     input wire clk,
//     input wire rst_n,
//     output wire out
// );
//     localparam TICK_WIDTH = 64;
//     localparam TICK_HIGH = TICK_WIDTH - 1;

//     reg out_reg, out_reg_next;
//     assign out = out_reg;

//     reg [TICK_HIGH:0] timer_reg, timer_reg_next;

//     always @(posedge clk or negedge rst_n) begin
//         if (!rst_n) begin
//             out_reg <= 1'b0;
//             timer_reg <= {TICK_WIDTH{1'b0}};
//         end
//         else begin
//             out_reg <= out_reg_next;
//             timer_reg <= timer_reg_next;
//         end
//     end

//     always @(*) begin
//         out_reg_next = out_reg;
//         timer_reg_next = timer_reg;

//         if (timer_reg == DIVISOR - 1) begin
//             timer_reg_next = {TICK_WIDTH{1'b0}};
//             out_reg_next = ~out_reg;
//         end
//         else begin
//             timer_reg_next = timer_reg + 1;
//         end
//     end
// endmodule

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