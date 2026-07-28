module riscv_cpu (
    input         clk, reset,
    output [31:0] PC,
    input  [31:0] Instr,
    output        MemWrite,
    output [31:0] Mem_WrAddr, Mem_WrData,
    output [31:0] WriteData,    // ← ADDED: Missing WriteData output port
    output [3:0]  Mem_ByteEn,
    input  [31:0] ReadData,
    output [31:0] Result
);

    wire [1:0]  ResultSrc, PCSrc, SrcA_sel;
    wire [2:0]  ImmSrc;
    wire [3:0]  ALUControl;
    wire        ALUSrc, RegWrite;
    wire        Zero, Equal, Less, LessU, take_branch;

    controller ctrl (
        .op(Instr[6:0]),
        .funct3(Instr[14:12]),
        .funct7b5(Instr[30]),
        .take_branch(take_branch),
        .ResultSrc(ResultSrc),
        .MemWrite(MemWrite),
        .PCSrc(PCSrc),
        .ALUSrc(ALUSrc),
        .RegWrite(RegWrite),
        .ImmSrc(ImmSrc),
        .ALUControl(ALUControl),
        .SrcA_sel(SrcA_sel)
    );

    datapath dp (
        .clk(clk),
        .reset(reset),
        .ResultSrc(ResultSrc),
        .PCSrc(PCSrc),
        .ALUSrc(ALUSrc),
        .RegWrite(RegWrite),
        .ImmSrc(ImmSrc),
        .ALUControl(ALUControl),
        .SrcA_sel(SrcA_sel),
        .Zero(Zero),
        .Equal(Equal),
        .Less(Less),
        .LessU(LessU),
        .PC(PC),
        .Instr(Instr),
        .Mem_WrAddr(Mem_WrAddr),
        .Mem_WrData(Mem_WrData),
        .WriteData(WriteData),      // ← ADDED: Connect WriteData output
        .Mem_ByteEn(Mem_ByteEn),
        .ReadData(ReadData),
        .Result(Result),
        .take_branch(take_branch)
    );

endmodule
