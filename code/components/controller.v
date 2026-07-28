// controller.v - Fixed version with correct branch logic

module controller (
    input  [6:0]  op,
    input  [2:0]  funct3,
    input         funct7b5,
    input         take_branch,    // From datapath branch_unit (FIXED)

    output [1:0]  ResultSrc,
    output        MemWrite,
    output [1:0]  PCSrc,
    output        ALUSrc,
    output        RegWrite,
    output [2:0]  ImmSrc,
    output [3:0]  ALUControl,
    output [1:0]  SrcA_sel
);

    wire [1:0] ALUOp;
    wire       Branch;
    wire       Jump;
    wire       JumpReg;

    main_decoder md (
        .op(op),
        .ResultSrc(ResultSrc),
        .MemWrite(MemWrite),
        .Branch(Branch),
        .ALUSrc(ALUSrc),
        .RegWrite(RegWrite),
        .Jump(Jump),
        .JumpReg(JumpReg),
        .ImmSrc(ImmSrc),
        .ALUOp(ALUOp),
        .SrcA_sel(SrcA_sel)
    );

    alu_decoder ad (
        .opb5(op[5]),
        .funct3(funct3),
        .funct7b5(funct7b5),
        .ALUOp(ALUOp),
        .ALUControl(ALUControl)
    );

    // PCSrc encodings
    localparam PC_SRC_PC4    = 2'b00;
    localparam PC_SRC_BRANCH = 2'b01;
    localparam PC_SRC_JALR   = 2'b10;

    // FIXED: Use take_branch signal from datapath instead of Zero flag
    assign PCSrc = JumpReg ? PC_SRC_JALR :
                   ((take_branch && Branch) || Jump) ? PC_SRC_BRANCH :
                   PC_SRC_PC4;

endmodule