module top;

    reg [2:0] oc_dut;
    reg [3:0] a_dut;
    reg [3:0] b_dut;
    wire [3:0] f_dut;
    alu alu_unit(.oc(oc_dut), .a(a_dut), .b(b_dut), .f(f_dut));

    reg clk_dut;
    reg rst_n_dut;
    reg cl_dut;
    reg ld_dut;
    reg [3:0] in_dut;
    reg inc_dut;
    reg dec_dut;
    reg sr_dut;
    reg ir_dut;
    reg sl_dut;
    reg il_dut;
    wire [3:0] out_dut;
    register register_unit(
        .clk(clk_dut),
        .rst_n(rst_n_dut),
        .cl(cl_dut),
        .ld(ld_dut),
        .in(in_dut),
        .inc(inc_dut),
        .dec(dec_dut),
        .sr(sr_dut),
        .ir(ir_dut),
        .sl(sl_dut),
        .il(il_dut),
        .out(out_dut)
    );

    integer i;

    initial begin
        for(i = 0; i <= 11'b11111111111; i = i + 1) begin
            {oc_dut, a_dut, b_dut} = i;
            #5;
        end
        $stop;


        clk_dut = 1'b0; rst_n_dut = 1'b0; cl_dut = 1'b0;
        ld_dut = 1'b0; in_dut = 4'h0; inc_dut = 1'b0;
        dec_dut = 1'b0; sr_dut = 1'b0; ir_dut = 1'b0;
        sl_dut = 1'b0; il_dut = 1'b0;
        #2; rst_n_dut = 1'b1;
        repeat (1000) begin
            #10;
            in_dut = $urandom_range(15);
            inc_dut = $urandom % 2;
            dec_dut = $urandom % 2;
            cl_dut = $urandom % 2;
            ld_dut = $urandom % 2;
            sr_dut = $urandom % 2;
            sl_dut = $urandom % 2;
            ir_dut = $urandom % 2;
            il_dut = $urandom % 2;
        end
        #10 $finish;
    end
    
    always begin
        #5; clk_dut = ~clk_dut;
    end

    always @(out_dut) begin
        $strobe(
                "time = %5d, cl = %b, ld = %b, in = %b, inc = %b, dec = %b, sr = %b, ir = %b, sl = %b, il = %b, out = %b", 
                $time, cl_dut, ld_dut, in_dut, inc_dut, dec_dut, sr_dut, ir_dut, sl_dut, il_dut, out_dut 
        );
    end

    initial begin
        $monitor("Vreme = %2d, oc = %b, a = %b, b = %b, out = %b", $time, oc_dut, a_dut, b_dut, f_dut);
    end

endmodule