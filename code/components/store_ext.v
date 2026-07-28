// OPTIMIZED: Efficient store extension logic
module store_ext (
    input  [2:0]  funct3,
    input  [31:0] addr,
    input  [31:0] rs2_data,
    output reg [3:0] byte_en,
    output reg [31:0] store_data
);

    // Optimized combinational logic
    always @(*) begin
        case (funct3)
            3'b010: begin // SW
                byte_en = 4'b1111;
                store_data = rs2_data;
            end
            3'b000: begin // SB  
                byte_en = 4'b0001 << addr[1:0];
                store_data = rs2_data << (addr[1:0] * 8);
            end
            3'b001: begin // SH
                byte_en = addr[1] ? 4'b1100 : 4'b0011;
                store_data = addr[1] ? {rs2_data[15:0], 16'b0} : {16'b0, rs2_data[15:0]};
            end
            default: begin
                byte_en = 4'b0000;
                store_data = 32'b0;
            end
        endcase
    end

endmodule
