// OPTIMIZED: Efficient load extension with parallel logic
module load_ext (
    input  [2:0]  funct3,
    input  [31:0] addr,
    input  [31:0] ReadData,
    output reg [31:0] ExtData
);

    // Extract bytes in parallel for efficiency
    wire [7:0]  byte_data [0:3];
    assign byte_data[0] = ReadData[7:0];
    assign byte_data[1] = ReadData[15:8];
    assign byte_data[2] = ReadData[23:16];
    assign byte_data[3] = ReadData[31:24];
    
    // Extract halfwords
    wire [15:0] hword_data [0:1];
    assign hword_data[0] = ReadData[15:0];
    assign hword_data[1] = ReadData[31:16];
    
    // Optimized selection logic
    wire [7:0]  selected_byte = byte_data[addr[1:0]];
    wire [15:0] selected_hword = hword_data[addr[1]];
    
    always @(*) begin
        case (funct3)
            3'b010: ExtData = ReadData;                                    // LW
            3'b000: ExtData = {{24{selected_byte[7]}}, selected_byte};     // LB
            3'b001: ExtData = {{16{selected_hword[15]}}, selected_hword};  // LH
            3'b100: ExtData = {24'b0, selected_byte};                      // LBU
            3'b101: ExtData = {16'b0, selected_hword};                     // LHU
            default: ExtData = ReadData;
        endcase
    end

endmodule
