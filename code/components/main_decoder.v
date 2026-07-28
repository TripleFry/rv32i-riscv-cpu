// CONSERVATIVE: Same control signals, optimized structure
module main_decoder (
    input  [6:0]  op,
    output [1:0]  ResultSrc,
    output        MemWrite,
    output        Branch,
    output        ALUSrc,
    output        RegWrite,
    output        Jump,
    output        JumpReg,
    output [2:0]  ImmSrc,
    output [1:0]  ALUOp,
    output [1:0]  SrcA_sel
);

    // Keep original encodings (UNCHANGED)
    localparam IMM_I = 3'b000;
    localparam IMM_S = 3'b001;
    localparam IMM_B = 3'b010;
    localparam IMM_J = 3'b011;
    localparam IMM_U = 3'b100;

    localparam RESULT_ALU      = 2'b00;
    localparam RESULT_LOAD     = 2'b01;
    localparam RESULT_PC4      = 2'b10;
    localparam RESULT_PCTARGET = 2'b11;

    localparam SRCA_RS1  = 2'b00;
    localparam SRCA_PC   = 2'b01;
    localparam SRCA_ZERO = 2'b10;

    // OPTIMIZATION: Use single reg instead of multiple assignments
    reg [14:0] controls;

    always @(*) begin
        case (op)
            7'b0000011: controls = {1'b1, IMM_I, SRCA_RS1, 1'b1, 1'b0, RESULT_LOAD, 1'b0, 2'b00, 1'b0, 1'b0}; // LOAD
            7'b0100011: controls = {1'b0, IMM_S, SRCA_RS1, 1'b1, 1'b1, RESULT_ALU,  1'b0, 2'b00, 1'b0, 1'b0}; // STORE
            7'b0110011: controls = {1'b1, IMM_I, SRCA_RS1, 1'b0, 1'b0, RESULT_ALU,  1'b0, 2'b10, 1'b0, 1'b0}; // R-type
            7'b0010011: controls = {1'b1, IMM_I, SRCA_RS1, 1'b1, 1'b0, RESULT_ALU,  1'b0, 2'b10, 1'b0, 1'b0}; // I-type ALU
            7'b1100011: controls = {1'b0, IMM_B, SRCA_RS1, 1'b0, 1'b0, RESULT_ALU,  1'b1, 2'b01, 1'b0, 1'b0}; // BRANCH
            7'b1101111: controls = {1'b1, IMM_J, SRCA_RS1, 1'b0, 1'b0, RESULT_PC4,  1'b0, 2'b00, 1'b1, 1'b0}; // JAL
            7'b1100111: controls = {1'b1, IMM_I, SRCA_RS1, 1'b1, 1'b0, RESULT_PC4,  1'b0, 2'b00, 1'b0, 1'b1}; // JALR
            7'b0110111: controls = {1'b1, IMM_U, SRCA_ZERO,1'b1, 1'b0, RESULT_ALU,  1'b0, 2'b00, 1'b0, 1'b0}; // LUI
            7'b0010111: controls = {1'b1, IMM_U, SRCA_PC,  1'b1, 1'b0, RESULT_PCTARGET, 1'b0, 2'b00, 1'b0, 1'b0}; // AUIPC
            default:    controls = 15'b0;  // OPTIMIZATION: Use sized constant
        endcase
    end

    assign {RegWrite, ImmSrc, SrcA_sel, ALUSrc, MemWrite, ResultSrc, Branch, ALUOp, Jump, JumpReg} = controls;

endmodule
