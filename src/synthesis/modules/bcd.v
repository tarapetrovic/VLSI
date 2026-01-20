module bcd(
    input wire [5:0] in,
    output wire [3:0] ones,
    output wire [3:0] tens
);

    // assign ones = {in % 10}[3:0];
    // assign tens = {in / 10}[3:0];
    assign ones = (in % 10) & 4'hF;
    assign tens = (in / 10) & 4'hF;
endmodule