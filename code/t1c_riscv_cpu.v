module t1c_riscv_cpu (
    input         clk, reset,
    input         Ext_MemWrite,
    input  [31:0] Ext_WriteData, Ext_DataAdr,
    output        MemWrite,
    output [31:0] WriteData, DataAdr, ReadData,
    output [31:0] PC, Result
);

wire [31:0] Instr;
wire [31:0] DataAdr_rv32, WriteData_rv32, ReadData_from_mem;
wire [31:0] WriteData_rv32_raw;
wire [3:0]  Mem_ByteEn_rv32;
wire        MemWrite_rv32;

riscv_cpu rvcpu (
    .clk(clk),
    .reset(reset),
    .PC(PC),
    .Instr(Instr),
    .MemWrite(MemWrite_rv32),
    .Mem_WrAddr(DataAdr_rv32),
    .Mem_WrData(WriteData_rv32),         // ← This is the ALIGNED store data
    .WriteData(WriteData_rv32_raw),      // ← This is the RAW register data
    .Mem_ByteEn(Mem_ByteEn_rv32),
    .ReadData(ReadData_from_mem),
    .Result(Result)
);

instr_mem instrmem (
    .instr_addr(PC),
    .instr(Instr)
);

// *** FIX: Use WriteData_rv32 (aligned data) for memory writes ***
data_mem datamem (
    .clk(clk),
    .wr_en(MemWrite),
    .wr_addr(DataAdr_rv32),
    .wr_data(WriteData_rv32),            // ← FIXED: Use aligned store data!
    .byte_en(Mem_ByteEn_rv32),
    .rd_data_mem(ReadData_from_mem)
);

// External control multiplexing
assign MemWrite  = (Ext_MemWrite && reset) ? 1'b1 : MemWrite_rv32;
assign WriteData = (Ext_MemWrite && reset) ? Ext_WriteData : WriteData_rv32_raw;  // ← Testbench gets raw data
assign DataAdr   = reset ? Ext_DataAdr : DataAdr_rv32;
assign ReadData  = ReadData_from_mem;

endmodule
