module cpu #(
    parameter ADDR_WIDTH = 6,
    parameter DATA_WIDTH = 16
)(
    input wire clk,
    input wire rst_n,
    input wire [DATA_WIDTH - 1:0] mem,
    input wire [DATA_WIDTH - 1:0] in,
    input wire control,
    output wire status,
    output wire we,
    output wire [ADDR_WIDTH - 1:0] addr,
    output wire [DATA_WIDTH - 1:0] data,
    output wire [DATA_WIDTH - 1:0] out,
    output wire [ADDR_WIDTH - 1:0] pc,
    output wire [ADDR_WIDTH - 1:0] sp
);

    reg [DATA_WIDTH - 1:0] out_reg, out_reg_next;
    assign out = out_reg;

    reg we_reg, we_reg_next;
    assign we = we_reg;

    reg status_reg, status_reg_next;
    assign status = status_reg;

    // PC Register
    localparam PC_START_ADDR = 8;
    reg pc_cl, pc_ld, pc_inc, pc_dec, pc_sr, pc_ir, pc_sl, pc_il;
    reg [ADDR_WIDTH - 1:0] pc_in;

    register #(
        .DATA_WIDTH(ADDR_WIDTH)
    ) pc_reg (
        .clk(clk),
        .rst_n(rst_n),
        .cl(pc_cl),
        .ld(pc_ld),
        .in(pc_in),
        .inc(pc_inc),
        .dec(pc_dec),
        .sr(pc_sr),
        .ir(pc_ir),
        .sl(pc_sl),
        .il(pc_il),
        .out(pc)
    );

    // SP register.
    reg sp_cl, sp_ld, sp_inc, sp_dec, sp_sr, sp_ir, sp_sl, sp_il;
    reg [ADDR_WIDTH - 1:0] sp_in;

    register #(
        .DATA_WIDTH(ADDR_WIDTH)
    ) sp_reg (
        .clk(clk),
        .rst_n(rst_n),
        .cl(sp_cl),
        .ld(sp_ld),
        .in(sp_in),
        .inc(sp_inc),
        .dec(sp_dec),
        .sr(sp_sr),
        .ir(sp_ir),
        .sl(sp_sl),
        .il(sp_il),
        .out(sp)
    );

    // IR register.
    localparam IR_WIDTH = 32;
    reg ir_cl, ir_ld, ir_inc, ir_dec, ir_sr, ir_ir, ir_sl, ir_il;
    reg [IR_WIDTH - 1:0] ir_in;
    wire [IR_WIDTH - 1:0] ir_out;

    register #(
        .DATA_WIDTH(IR_WIDTH)
    ) ir_reg (
        .clk(clk),
        .rst_n(rst_n),
        .cl(ir_cl),
        .ld(ir_ld),
        .in(ir_in),
        .inc(ir_inc),
        .dec(ir_dec),
        .sr(ir_sr),
        .ir(ir_ir),
        .sl(ir_sl),
        .il(ir_il),
        .out(ir_out)
    );

    // MAR register.
    reg mar_cl, mar_ld, mar_inc, mar_dec, mar_sr, mar_ir, mar_sl, mar_il;
    reg [ADDR_WIDTH - 1:0] mar_in;
    wire [ADDR_WIDTH - 1:0] mar_out;
    assign addr = mar_out;
    register #(
        .DATA_WIDTH(ADDR_WIDTH)
    ) mar_reg (
        .clk(clk),
        .rst_n(rst_n),
        .cl(mar_cl),
        .ld(mar_ld),
        .in(mar_in),
        .inc(mar_inc),
        .dec(mar_dec),
        .sr(mar_sr),
        .ir(mar_ir),
        .sl(mar_sl),
        .il(mar_il),
        .out(mar_out)
    );

    // MDR register.
    reg mdr_cl, mdr_ld, mdr_inc, mdr_dec, mdr_sr, mdr_ir, mdr_sl, mdr_il;
    reg [DATA_WIDTH - 1:0] mdr_in;
    wire [DATA_WIDTH - 1:0] mdr_out;
    assign data = mdr_out;
    register #(
        .DATA_WIDTH(DATA_WIDTH)
    ) mdr_reg (
        .clk(clk),
        .rst_n(rst_n),
        .cl(mdr_cl),
        .ld(mdr_ld),
        .in(mdr_in),
        .inc(mdr_inc),
        .dec(mdr_dec),
        .sr(mdr_sr),
        .ir(mdr_ir),
        .sl(mdr_sl),
        .il(mdr_il),
        .out(mdr_out)
    );

    // A register.
    reg a_cl, a_ld, a_inc, a_dec, a_sr, a_ir, a_sl, a_il;
    reg [DATA_WIDTH - 1:0] a_in;
    wire [DATA_WIDTH - 1:0] a_out;

    register #(
        .DATA_WIDTH(DATA_WIDTH)
    ) a_reg (
        .clk(clk),
        .rst_n(rst_n),
        .cl(a_cl),
        .ld(a_ld),
        .in(a_in),
        .inc(a_inc),
        .dec(a_dec),
        .sr(a_sr),
        .ir(a_ir),
        .sl(a_sl),
        .il(a_il),
        .out(a_out)
    );

    // ind_x register.
    reg ind_x_cl, ind_x_ld, ind_x_inc, ind_x_dec, ind_x_sr, ind_x_ir, ind_x_sl, ind_x_il;
    reg [DATA_WIDTH - 1:0] ind_x_in;
    wire [DATA_WIDTH - 1:0] ind_x_out;

    register #(
        .DATA_WIDTH(DATA_WIDTH)
    ) ind_x_reg (
        .clk(clk),
        .rst_n(rst_n),
        .cl(ind_x_cl),
        .ld(ind_x_ld),
        .in(ind_x_in),
        .inc(ind_x_inc),
        .dec(ind_x_dec),
        .sr(ind_x_sr),
        .ir(ind_x_ir),
        .sl(ind_x_sl),
        .il(ind_x_il),
        .out(ind_x_out)
    );

    //alu
    reg [2:0] alu_oc;
    reg [DATA_WIDTH - 1:0] alu_a;
    reg [DATA_WIDTH - 1:0] alu_b;
    wire [DATA_WIDTH - 1:0] alu_f;

    alu #(
        .DATA_WIDTH(DATA_WIDTH)
    ) alu_inst (
        .oc(alu_oc),
        .a(alu_a),
        .b(alu_b),
        .f(alu_f)
    );

    reg [DATA_WIDTH - 1:0] secondWord;

    // ------------------------------------------------------
    localparam DIRECT_ADDRESING = 1'b0;
    localparam INDIRECT_ADDRESING = 1'b1;

    localparam FIRST_OPPERAND_ADDRESSING_OFFSET = 11;
    localparam FIRST_OPERAND_OFFSET_START = 8;
    localparam FIRST_OPERAND_OFFSET_END = 10;

    localparam SECOND_OPPERAND_ADDRESSING_OFFSET = 7;
    localparam SECOND_OPERAND_OFFSET_START = 4;
    localparam SECOND_OPERAND_OFFSET_END = 6;

    localparam THIRD_OPPERAND_ADDRESSING_OFFSET = 3;
    localparam THIRD_OPERAND_OFFSET_START = 0;
    localparam THIRD_OPERAND_OFFSET_END = 2;

    localparam OPERATION_CODE_OFFSET_START = 12;
    localparam OPERATION_CODE_OFFSET_END = 15;
    // ------------------------------------------------------
    localparam MOV_OP_CODE = 4'b0000;
    localparam ADD_OP_CODE = 4'b0001;
    localparam SUB_OP_CODE = 4'b0010;
    localparam MUL_OP_CODE = 4'b0011;
    localparam DIV_OP_CODE = 4'b0100;
    localparam IN_OP_CODE  = 4'b0111;
    localparam OUT_OP_CODE = 4'b1000;
    localparam STOP_OP_CODE = 4'b1111;
    localparam ADD2_OP_CODE = 4'b0101; //modifikacija
    // ------------------------------------------------------
    // ALU op codes
    localparam ADD_ALU_OP_CODE = 3'b000;
    localparam SUB_ALU_OP_CODE = 3'b001;
    localparam MUL_ALU_OP_CODE = 3'b010;
    localparam DIV_ALU_OP_CODE = 3'b011;
    localparam NOT_ALU_OP_CODE = 3'b100;
    localparam XOR_ALU_OP_CODE = 3'b101;
    localparam OR_ALU_OP_CODE = 3'b110;
    localparam AND_ALU_OP_CODE  = 3'b111;
    // ------------------------------------------------------
    // ------------------------------------------------------
    // States
    
    // reset

    localparam RESET_STATE = 0;

    // Fetch instruction.
    localparam FETCH_STATE_MAR_IN = 1;
    localparam FETCH_STATE_MEM_READ = 2;
    localparam FETCH_STATE_MDR_IN = 3;
    localparam FETCH_STATE_IR_IN = 4;

    // Decode 
    localparam DECODE_STATE_MAR_IN_X = 5;
    localparam DECODE_STATE_MEM_READ_X = 6;
    localparam DECODE_STATE_MDR_IN_X = 7;
    localparam DECODE_STATE_MAR_IN_X_INDIRECT = 8;
    localparam DECODE_STATE_MDR_MEM_READ_X_INDIRECT = 9;
    localparam DECODE_STATE_MDR_IN_X_INDIRECT = 10;
    localparam DECODE_STATE_IR_IN_X = 11;

    localparam DECODE_STATE_MAR_IN_Y = 12;
    localparam DECODE_STATE_MEM_READ_Y = 13;
    localparam DECODE_STATE_MDR_IN_Y = 14;
    localparam DECODE_STATE_MAR_IN_Y_INDIRECT = 15;
    localparam DECODE_STATE_MDR_MEM_READ_Y_INDIRECT = 16;
    localparam DECODE_STATE_MDR_IN_Y_INDIRECT = 17;
    localparam DECODE_STATE_IR_EXTRA_IN_Y = 18;
    
    localparam DECODE_STATE_MAR_IN_Z = 19;
    localparam DECODE_STATE_MEM_READ_Z = 20;
    localparam DECODE_STATE_MDR_IN_Z = 21;
    localparam DECODE_STATE_MAR_IN_Z_INDIRECT = 22;
    localparam DECODE_STATE_MDR_MEM_READ_Z_INDIRECT = 23;
    localparam DECODE_STATE_MDR_IN_Z_INDIRECT = 24;
    localparam DECODE_STATE_A_IN_Z = 25;

    // Execute instruction.

    localparam EXECUTE_STATE_1 = 26;
    localparam EXECUTE_STATE_2 = 27;
    localparam EXECUTE_STATE_3 = 28;


    //modifikacija
    localparam FETCH_STATE_SECOND_WORD_MAR_IN = 29;
    localparam FETCH_STATE_SECOND_WORD_MEM_READ = 30;
    localparam FETCH_STATE_SECOND_WORD_MDR_IN = 31;
    localparam FETCH_STATE_SECOND_WORD_IR_IN = 32;



    reg [5:0] state_reg, state_reg_next;

    // ------------------------------------------------------
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state_reg <= RESET_STATE;
            out_reg <= {DATA_WIDTH{1'b0}};
            we_reg <= 1'b0;
            status_reg <= 1'b0;
        end
        else begin
            state_reg <= state_reg_next;
            out_reg <= out_reg_next;
            we_reg <= we_reg_next;
            status_reg <= status_reg_next;
        end
    end

    always @(*) begin 
        // Default control signals values.
        pc_in = pc; pc_cl = 1'b0; pc_ld = 1'b0; pc_inc = 1'b0; pc_dec = 1'b0; pc_sr = 1'b0; pc_ir = 1'b0; pc_sl = 1'b0; pc_il = 1'b0;
        sp_in = sp; sp_cl = 1'b0; sp_ld = 1'b0; sp_inc = 1'b0; sp_dec = 1'b0; sp_sr = 1'b0; sp_ir = 1'b0; sp_sl = 1'b0; sp_il = 1'b0;
        ir_in = ir_out; ir_cl = 1'b0; ir_ld = 1'b0; ir_inc = 1'b0; ir_dec = 1'b0; ir_sr = 1'b0; ir_ir = 1'b0; ir_sl = 1'b0; ir_il = 1'b0;
        mar_in = mar_out; mar_cl = 1'b0; mar_ld = 1'b0; mar_inc = 1'b0; mar_dec = 1'b0; mar_sr = 1'b0; mar_ir = 1'b0; mar_sl = 1'b0; mar_il = 1'b0;
        mdr_in = mem; mdr_cl = 1'b0; mdr_ld = 1'b0; mdr_inc = 1'b0; mdr_dec = 1'b0; mdr_sr = 1'b0; mdr_ir = 1'b0; mdr_sl = 1'b0; mdr_il = 1'b0;
        a_in = a_out; a_cl = 1'b0; a_ld = 1'b0; a_inc = 1'b0; a_dec = 1'b0; a_sr = 1'b0; a_ir = 1'b0; a_sl = 1'b0; a_il = 1'b0;
        ind_x_in = ind_x_out; ind_x_cl = 1'b0; ind_x_ld = 1'b0; ind_x_inc = 1'b0; ind_x_dec = 1'b0; ind_x_sr = 1'b0; ind_x_ir = 1'b0; ind_x_sl = 1'b0; ind_x_il = 1'b0;
        alu_oc = 3'b000; alu_a = {DATA_WIDTH{1'b0}}; alu_b = {DATA_WIDTH{1'b0}}; 
        state_reg_next = state_reg;
        out_reg_next = out_reg;
        we_reg_next = 1'b0;
        status_reg_next = 1'b0;

        case (state_reg)
            RESET_STATE: begin
                pc_in = {ADDR_WIDTH{1'b0}} + PC_START_ADDR;
                pc_ld = 1'b1;
                sp_in = {ADDR_WIDTH{1'b1}};
                sp_ld = 1'b1;
                state_reg_next = FETCH_STATE_MAR_IN;
            end
            FETCH_STATE_MAR_IN: begin
                mar_in = pc;
                mar_ld = 1'b1;
                state_reg_next = FETCH_STATE_MEM_READ;
            end
            FETCH_STATE_MEM_READ: begin
                pc_inc = 1'b1;
                we_reg_next = 1'b0;
                state_reg_next = FETCH_STATE_MDR_IN;
            end
            FETCH_STATE_MDR_IN: begin
                mdr_ld = 1'b1;
                state_reg_next = FETCH_STATE_IR_IN;
            end
            FETCH_STATE_IR_IN: begin
                ir_in[15:0] = mdr_out;
                ir_ld = 1'b1;
            
                // prefetch opcode.
                case (mdr_out[OPERATION_CODE_OFFSET_END:OPERATION_CODE_OFFSET_START])
                    MOV_OP_CODE: begin
                        // check first operand addressing mode.
                        if(mdr_out[FIRST_OPERAND_OFFSET_END:FIRST_OPERAND_OFFSET_START] == 4'b0000) 
                            state_reg_next = FETCH_STATE_MAR_IN;
                        else begin
                                // check first operand addressing mode.
                            if(mdr_out[FIRST_OPPERAND_ADDRESSING_OFFSET] == INDIRECT_ADDRESING) 
                                state_reg_next = DECODE_STATE_MAR_IN_X_INDIRECT;
                            else 
                                state_reg_next = DECODE_STATE_MAR_IN_Y;
                        end
                    end
                    ADD_OP_CODE,
                    SUB_OP_CODE,
                    MUL_OP_CODE: begin
                        // check first operand addressing mode.
                        if(mdr_out[FIRST_OPPERAND_ADDRESSING_OFFSET] == INDIRECT_ADDRESING) 
                            state_reg_next = DECODE_STATE_MAR_IN_X_INDIRECT;
                        else 
                            state_reg_next = DECODE_STATE_MAR_IN_Y;
                    end
                    IN_OP_CODE: begin
                        if(mdr_out[FIRST_OPPERAND_ADDRESSING_OFFSET] == INDIRECT_ADDRESING) 
                            state_reg_next = DECODE_STATE_MAR_IN_X_INDIRECT;
                        else
                            state_reg_next = EXECUTE_STATE_1;
                    end
                    OUT_OP_CODE: begin
                        state_reg_next = DECODE_STATE_MAR_IN_X;
                    end
                    DIV_OP_CODE: begin
                        // DIV doesn't work.
                        state_reg_next = RESET_STATE;
                    end
                    STOP_OP_CODE: begin
                        state_reg_next = DECODE_STATE_MAR_IN_X;
                    end
                    ADD2_OP_CODE: begin
                        if (mdr_out[SECOND_OPERAND_OFFSET_END:SECOND_OPERAND_OFFSET_START] != 4'b0000)
                            state_reg_next = FETCH_STATE_MAR_IN;
                        else
                        // check first operand addressing mode.
                        if(mdr_out[FIRST_OPPERAND_ADDRESSING_OFFSET] == INDIRECT_ADDRESING) 
                            state_reg_next = DECODE_STATE_MAR_IN_X_INDIRECT;
                        else 
                            state_reg_next = DECODE_STATE_MAR_IN_Z;
                    end

                endcase;
            end
            DECODE_STATE_MAR_IN_X: begin
                mar_in = {{3{1'b0}}, ir_out[FIRST_OPERAND_OFFSET_END:FIRST_OPERAND_OFFSET_START]};
                mar_ld = 1'b1;
                state_reg_next = DECODE_STATE_MEM_READ_X;
            end
            DECODE_STATE_MEM_READ_X: begin
                // memory read happens here.
                we_reg_next = 1'b0;
                state_reg_next = DECODE_STATE_MDR_IN_X;
            end
            DECODE_STATE_MDR_IN_X: begin
                mdr_ld = 1'b1;
                if(ir_out[FIRST_OPPERAND_ADDRESSING_OFFSET] == DIRECT_ADDRESING) 
                    state_reg_next = DECODE_STATE_IR_IN_X;
                else 
                    state_reg_next = DECODE_STATE_MAR_IN_X_INDIRECT;
            end
            DECODE_STATE_MAR_IN_X_INDIRECT: begin
                case (ir_out[OPERATION_CODE_OFFSET_END:OPERATION_CODE_OFFSET_START])
                    MOV_OP_CODE,
                    ADD_OP_CODE,
                    SUB_OP_CODE,
                    MUL_OP_CODE,
                    IN_OP_CODE,
                    ADD2_OP_CODE: begin
                        mar_in = {{3{1'b0}}, ir_out[FIRST_OPERAND_OFFSET_END:FIRST_OPERAND_OFFSET_START]};
                    end
                    default: begin // for out and stop
                        mar_in = mdr_out[ADDR_WIDTH-1:0];
                    end
                endcase;

                mar_ld = 1'b1;
                state_reg_next = DECODE_STATE_MDR_MEM_READ_X_INDIRECT;
            end
            DECODE_STATE_MDR_MEM_READ_X_INDIRECT: begin
                // memory read happens here.
                we_reg_next = 1'b0;
                state_reg_next = DECODE_STATE_MDR_IN_X_INDIRECT;
            end
            DECODE_STATE_MDR_IN_X_INDIRECT: begin
                mdr_in = mem;
                mdr_ld = 1'b1;
                state_reg_next = DECODE_STATE_IR_IN_X;
            end
            DECODE_STATE_IR_IN_X: begin
                ind_x_in = mdr_out;
                ind_x_ld = 1'b1;
                case (ir_out[OPERATION_CODE_OFFSET_END:OPERATION_CODE_OFFSET_START])
                    MOV_OP_CODE,
                    ADD_OP_CODE,
                    SUB_OP_CODE,
                    MUL_OP_CODE: begin
                        state_reg_next = DECODE_STATE_MAR_IN_Y;
                    end
                    DIV_OP_CODE: begin
                        // DIV doesn't work.
                        state_reg_next = RESET_STATE;
                    end
                    STOP_OP_CODE: begin
                        state_reg_next = DECODE_STATE_MAR_IN_Y;
                    end
                    IN_OP_CODE,
                    OUT_OP_CODE: begin
                        state_reg_next = EXECUTE_STATE_1;
                    end
                    ADD2_OP_CODE: begin
                        state_reg_next = DECODE_STATE_MAR_IN_Z;
                    end
                endcase;
            end
            DECODE_STATE_MAR_IN_Y: begin
                mar_in = {{13{1'b0}}, ir_out[SECOND_OPERAND_OFFSET_END:SECOND_OPERAND_OFFSET_START]};
                mar_ld = 1'b1;
                state_reg_next = DECODE_STATE_MEM_READ_Y;
            end
            DECODE_STATE_MEM_READ_Y: begin
                // memory read happens here.
                we_reg_next = 1'b0;
                state_reg_next = DECODE_STATE_MDR_IN_Y;
            end
            DECODE_STATE_MDR_IN_Y: begin
                mdr_in = mem;
                mdr_ld = 1'b1;
                if(ir_out[SECOND_OPPERAND_ADDRESSING_OFFSET] == DIRECT_ADDRESING) 
                    state_reg_next = DECODE_STATE_IR_EXTRA_IN_Y;
                else 
                    state_reg_next = DECODE_STATE_MAR_IN_Y_INDIRECT;
            end
            DECODE_STATE_MAR_IN_Y_INDIRECT: begin
                mar_in = mdr_out[ADDR_WIDTH-1:0];
                mar_ld = 1'b1;
                state_reg_next = DECODE_STATE_MDR_MEM_READ_Y_INDIRECT;
            end
            DECODE_STATE_MDR_MEM_READ_Y_INDIRECT: begin
                // memory read happens here.
                we_reg_next = 1'b0;
                state_reg_next = DECODE_STATE_MDR_IN_Y_INDIRECT;
            end
            DECODE_STATE_MDR_IN_Y_INDIRECT: begin
                mdr_in = mem;
                mdr_ld = 1'b1;
                state_reg_next = DECODE_STATE_IR_EXTRA_IN_Y;
            end
            DECODE_STATE_IR_EXTRA_IN_Y: begin
                ir_in = {mdr_out, ir_out[15:0]};
                ir_ld = 1'b1;
                if(ir_out[OPERATION_CODE_OFFSET_END:OPERATION_CODE_OFFSET_START] == IN_OP_CODE //greska??
                || (ir_out[OPERATION_CODE_OFFSET_END:OPERATION_CODE_OFFSET_START] == STOP_OP_CODE
                    && ir_out[THIRD_OPERAND_OFFSET_END:THIRD_OPERAND_OFFSET_START] == 3'b000)) 
                    state_reg_next = EXECUTE_STATE_1;
                else 
                    state_reg_next = DECODE_STATE_MAR_IN_Z;
            end
            DECODE_STATE_MAR_IN_Z: begin
                mar_in = {{13{1'b0}},ir_out[THIRD_OPERAND_OFFSET_END:THIRD_OPERAND_OFFSET_START]};
                mar_ld = 1'b1;
                state_reg_next = DECODE_STATE_MEM_READ_Z;
            end
            DECODE_STATE_MEM_READ_Z : begin
                // memory read happens here.
                we_reg_next = 1'b0;
                state_reg_next = DECODE_STATE_MDR_IN_Z;
            end
            DECODE_STATE_MDR_IN_Z: begin
                mdr_in = mem;
                mdr_ld = 1'b1;
                if(ir_out[THIRD_OPPERAND_ADDRESSING_OFFSET] == DIRECT_ADDRESING) 
                    state_reg_next = DECODE_STATE_A_IN_Z;
                else 
                    state_reg_next = DECODE_STATE_MAR_IN_Z_INDIRECT;
            end
            DECODE_STATE_MAR_IN_Z_INDIRECT: begin
                mar_in = mdr_out[ADDR_WIDTH-1:0];
                mar_ld = 1'b1;
                state_reg_next = DECODE_STATE_MDR_MEM_READ_Z_INDIRECT;
            end
            DECODE_STATE_MDR_MEM_READ_Z_INDIRECT: begin
                // memory read happens here.
                we_reg_next = 1'b0;
                state_reg_next = DECODE_STATE_MDR_IN_Z_INDIRECT;
            end
            DECODE_STATE_MDR_IN_Z_INDIRECT: begin
                mdr_in = mem;
                mdr_ld = 1'b1;
                state_reg_next = DECODE_STATE_A_IN_Z;
            end
            DECODE_STATE_A_IN_Z: begin
                a_in = mdr_out;
                a_ld = 1'b1;
                if (ir_out[OPERATION_CODE_OFFSET_END:OPERATION_CODE_OFFSET_START] == ADD2_OP_CODE) begin
                    state_reg_next = FETCH_STATE_SECOND_WORD_MAR_IN;
                end
                else state_reg_next = EXECUTE_STATE_1;
            end
            FETCH_STATE_SECOND_WORD_MAR_IN: begin
                mar_in = pc;
                mar_ld = 1'b1;
                state_reg_next = FETCH_STATE_SECOND_WORD_MEM_READ;
            end
            FETCH_STATE_SECOND_WORD_MEM_READ: begin
                pc_inc = 1'b1;
                we_reg_next = 1'b0;
                state_reg_next = FETCH_STATE_SECOND_WORD_MDR_IN;
            end
            FETCH_STATE_SECOND_WORD_MDR_IN: begin
                mdr_ld = 1'b1;
                state_reg_next = FETCH_STATE_SECOND_WORD_IR_IN;
            end
            FETCH_STATE_SECOND_WORD_IR_IN: begin
                secondWord = mdr_out;
                state_reg_next = EXECUTE_STATE_1;
            end

            EXECUTE_STATE_1: begin
                case (ir_out[OPERATION_CODE_OFFSET_END:OPERATION_CODE_OFFSET_START])
                    MOV_OP_CODE: begin
                        // MOV X, Y
                        // Y => X
                        // Y
                        mdr_in = ir_out[(IR_WIDTH-1):16];
                        mdr_ld = 1'b1;
                        // X
                        if(ir_out[FIRST_OPPERAND_ADDRESSING_OFFSET] == DIRECT_ADDRESING) 
                            mar_in = {{(ADDR_WIDTH - 3){1'b0}}, ir_out[FIRST_OPERAND_OFFSET_END:FIRST_OPERAND_OFFSET_START]};
                        else 
                            mar_in = ind_x_out[(ADDR_WIDTH-1):0];
                        mar_ld = 1'b1;
                        state_reg_next = EXECUTE_STATE_2;
                    end
                    ADD_OP_CODE: begin
                        // X <= Y + Z
                        alu_oc = ADD_ALU_OP_CODE; // ADD
                        alu_a = ir_out[(IR_WIDTH-1):16]; // Y
                        alu_b = a_out; // Z
                        mdr_in = alu_f;
                        mdr_ld = 1'b1;

                        if(ir_out[FIRST_OPPERAND_ADDRESSING_OFFSET] == DIRECT_ADDRESING) 
                            mar_in = {{(ADDR_WIDTH - 3){1'b0}}, ir_out[FIRST_OPERAND_OFFSET_END:FIRST_OPERAND_OFFSET_START]};
                        else 
                            mar_in = ind_x_out[(ADDR_WIDTH-1):0];
                        mar_ld = 1'b1;
                        state_reg_next = EXECUTE_STATE_2;
                    end
                    SUB_OP_CODE: begin
                        // X <= Y - Z
                        alu_oc = SUB_ALU_OP_CODE; // SUB
                        alu_a = ir_out[(IR_WIDTH-1):16]; // Y
                        alu_b = a_out; // Z
                        mdr_in = alu_f;
                        mdr_ld = 1'b1;

                        if(ir_out[FIRST_OPPERAND_ADDRESSING_OFFSET] == DIRECT_ADDRESING) 
                            mar_in = {{(ADDR_WIDTH - 3){1'b0}}, ir_out[FIRST_OPERAND_OFFSET_END:FIRST_OPERAND_OFFSET_START]};
                        else 
                            mar_in = ind_x_out[(ADDR_WIDTH-1):0];
                        mar_ld = 1'b1;
                        state_reg_next = EXECUTE_STATE_2;
                    end
                    MUL_OP_CODE: begin
                        // X <= Y * Z
                        alu_oc = MUL_ALU_OP_CODE; // MUL
                        alu_a = ir_out[(IR_WIDTH-1):16]; // Y
                        alu_b = a_out; // Z
                        mdr_in = alu_f;
                        mdr_ld = 1'b1;

                        if(ir_out[FIRST_OPPERAND_ADDRESSING_OFFSET] == DIRECT_ADDRESING) 
                            mar_in = {{(ADDR_WIDTH - 3){1'b0}}, ir_out[FIRST_OPERAND_OFFSET_END:FIRST_OPERAND_OFFSET_START]};
                        else 
                            mar_in = ind_x_out[(ADDR_WIDTH-1):0];
                        mar_ld = 1'b1;
                        state_reg_next = EXECUTE_STATE_2;
                    end 
                    IN_OP_CODE: begin
                        // IN X
                        status_reg_next = 1'b1;
                        if(control == 1'b1) begin
                            // input ready.
                            mdr_in = in;
                            mdr_ld = 1'b1; 
                            if(ir_out[FIRST_OPPERAND_ADDRESSING_OFFSET] == DIRECT_ADDRESING) 
                                mar_in = {{(ADDR_WIDTH - 3){1'b0}}, ir_out[FIRST_OPERAND_OFFSET_END:FIRST_OPERAND_OFFSET_START]};
                            else 
                                mar_in = ind_x_out[(ADDR_WIDTH-1):0];
                            mar_ld = 1'b1;
                            state_reg_next = EXECUTE_STATE_2;
                        end
                        else begin
                            // wait for input.
                            state_reg_next = EXECUTE_STATE_1;
                        end
                    end
                    OUT_OP_CODE: begin
                        // OUT X
                        out_reg_next = ind_x_out;
                        state_reg_next = FETCH_STATE_MAR_IN;
                    end
                    STOP_OP_CODE: begin
                        if(ir_out[FIRST_OPERAND_OFFSET_END:FIRST_OPERAND_OFFSET_START] != 3'b000) begin
                            // STOP X
                            out_reg_next = ind_x_out;
                        end 
                        state_reg_next = EXECUTE_STATE_2;
                    end
                    ADD2_OP_CODE: begin
                        //X <= Z + 2.rec
                        alu_oc = ADD_ALU_OP_CODE; // ADD
                        alu_a = a_out; // Z
                        alu_b = secondWord; // 2. rec
                        mdr_in = alu_f;
                        mdr_ld = 1'b1;

                        if(ir_out[FIRST_OPPERAND_ADDRESSING_OFFSET] == DIRECT_ADDRESING) 
                            mar_in = {{(ADDR_WIDTH - 3){1'b0}}, ir_out[FIRST_OPERAND_OFFSET_END:FIRST_OPERAND_OFFSET_START]};
                        else 
                            mar_in = ind_x_out[(ADDR_WIDTH-1):0];
                        mar_ld = 1'b1;
                        state_reg_next = EXECUTE_STATE_2;

                    end
                endcase;
            end
            EXECUTE_STATE_2: begin
                case (ir_out[OPERATION_CODE_OFFSET_END:OPERATION_CODE_OFFSET_START])
                    MOV_OP_CODE,
                    ADD_OP_CODE,
                    SUB_OP_CODE,
                    MUL_OP_CODE,
                    IN_OP_CODE,
                    ADD2_OP_CODE: begin
                        // write to memory
                        we_reg_next = 1'b1;
                        state_reg_next = FETCH_STATE_MAR_IN;    
                    end
                    STOP_OP_CODE: begin
                        if(ir_out[SECOND_OPERAND_OFFSET_END:SECOND_OPERAND_OFFSET_START] != 3'b000) begin
                            // STOP Y
                            out_reg_next = ir_out[(IR_WIDTH-1):16];
                        end 
                        state_reg_next = EXECUTE_STATE_3;
                    end
                endcase;
            end
            EXECUTE_STATE_3: begin
                if(ir_out[THIRD_OPERAND_OFFSET_END:THIRD_OPERAND_OFFSET_START] != 3'b000) begin
                    // STOP Y
                    out_reg_next = a_out;
                end 
                // spin.
                state_reg_next = EXECUTE_STATE_3;
            end
        endcase;
    end
endmodule