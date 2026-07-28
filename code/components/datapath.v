module datapath (
    input         clk,
    input         reset,
    input  [1:0]  ResultSrc,
    input  [1:0]  PCSrc,
    input         ALUSrc,
    input         RegWrite,
    input  [2:0]  ImmSrc,
    input  [3:0]  ALUControl,
    input  [1:0]  SrcA_sel,
    output        Zero,
    output        Equal,
    output        Less,
    output        LessU,
    output [31:0] PC,
    input  [31:0] Instr,
    output [31:0] Mem_WrAddr,
    output [31:0] Mem_WrData,
    output [31:0] WriteData,
    output [3:0]  Mem_ByteEn,
    input  [31:0] ReadData,
    output [31:0] Result,
    output        take_branch
);

    wire [31:0] PCNext, PCPlus4, PCTarget, JRTargetRaw, JRTarget;
    wire [31:0] ImmExt;
    wire [31:0] SrcA_reg;
    wire [31:0] SrcA_mux;
    wire [31:0] SrcB;
    wire [31:0] ALUResult;
    wire [31:0] LoadExt;
    wire [31:0] StoreData;

    // *** ADDED: Load pipeline registers for timing alignment ***
    reg [31:0] LoadDataReg;
    
    always @(posedge clk) begin
        LoadDataReg <= LoadExt;    // Pipeline load data every cycle
    end

    // next PC logic
    reset_ff #(32) pcreg (
        .clk(clk),
        .rst(reset),
        .d(PCNext),
        .q(PC)
    );

    adder pcadd4 (
        .a(PC),
        .b(32'd4),
        .sum(PCPlus4)
    );

    adder pcaddbranch (
        .a(PC),
        .b(ImmExt),
        .sum(PCTarget)
    );

    adder pcaddjalr (
        .a(SrcA_reg),
        .b(ImmExt),
        .sum(JRTargetRaw)
    );

    assign JRTarget = {JRTargetRaw[31:1], 1'b0};

    mux3 #(32) pcmux (
        .d0(PCPlus4),
        .d1(PCTarget),
        .d2(JRTarget),
        .sel(PCSrc),
        .y(PCNext)
    );

    reg_file rf (
        .clk(clk),
        .wr_en(RegWrite),
        .rd_addr1(Instr[19:15]),
        .rd_addr2(Instr[24:20]),
        .wr_addr(Instr[11:7]),
        .wr_data(Result),
        .rd_data1(SrcA_reg),
        .rd_data2(WriteData)
    );

    imm_extend ext (
        .instr(Instr),
        .immsrc(ImmSrc),
        .immext(ImmExt)
    );

    assign SrcA_mux = (SrcA_sel == 2'b01) ? PC :
                      (SrcA_sel == 2'b10) ? 32'b0 : SrcA_reg;

    mux2 #(32) srcbmux (
        .d0(WriteData),
        .d1(ImmExt),
        .sel(ALUSrc),
        .y(SrcB)
    );

    alu alu0 (
        .a(SrcA_mux),
        .b(SrcB),
        .alu_ctrl(ALUControl),
        .alu_out(ALUResult),
        .zero(Zero)
    );

    load_ext lext (
        .funct3(Instr[14:12]),
        .addr(ALUResult),
        .ReadData(ReadData),
        .ExtData(LoadExt)
    );

    // *** MODIFIED: Use pipelined load data for timing alignment ***
// In your datapath.v, change back to:
mux4 #(32) resultmux4 (
    .d0(ALUResult),
    .d1(LoadExt),        // Use direct LoadExt, not pipelined
    .d2(PCPlus4),
    .d3(PCTarget),
    .sel(ResultSrc),
    .y(Result)
);

// Remove the LoadDataReg and its always block


    store_ext sext (
        .funct3(Instr[14:12]),
        .addr(ALUResult),
        .rs2_data(WriteData),
        .byte_en(Mem_ByteEn),
        .store_data(StoreData)
    );

    assign Mem_WrAddr = ALUResult;    // Combinational for stores
    assign Mem_WrData = StoreData;

    cmp comparator (
        .a(SrcA_reg),
        .b(WriteData),
        .eq(Equal),
        .lt(Less),
        .ltu(LessU)
    );

    branch_unit bu (
        .funct3(Instr[14:12]),
        .equal(Equal),
        .less(Less),
        .lessu(LessU),
        .take_branch(take_branch)
    );

endmodule
