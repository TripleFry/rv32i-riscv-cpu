module data_mem #(parameter DATA_WIDTH = 32, ADDR_WIDTH = 32, MEM_SIZE = 64) (
    input                    clk,
    input                    wr_en,
    input  [ADDR_WIDTH-1:0]  wr_addr,
    input  [DATA_WIDTH-1:0]  wr_data,
    input  [3:0]             byte_en,
    output [DATA_WIDTH-1:0]  rd_data_mem
);

reg [DATA_WIDTH-1:0] data_ram [0:MEM_SIZE-1];

// *** INITIALIZE MEMORY TO ZERO (prevent xxxx) ***
integer i;
initial begin
    for (i = 0; i < MEM_SIZE; i = i + 1) begin
        data_ram[i] = 32'h00000000;
    end
end

// Combinational read logic
assign rd_data_mem = data_ram[wr_addr[31:2] % MEM_SIZE];

// *** ENHANCED: Synchronous write with proper byte enable handling ***
always @(posedge clk) begin
    if (wr_en) begin
        
        if (byte_en[0]) data_ram[wr_addr[31:2] % MEM_SIZE][7:0]   <= wr_data[7:0];
        if (byte_en[1]) data_ram[wr_addr[31:2] % MEM_SIZE][15:8]  <= wr_data[15:8];
        if (byte_en[2]) data_ram[wr_addr[31:2] % MEM_SIZE][23:16] <= wr_data[23:16];
        if (byte_en[3]) data_ram[wr_addr[31:2] % MEM_SIZE][31:24] <= wr_data[31:24];
    end
end

endmodule
