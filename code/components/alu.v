// CONSERVATIVE: Same logic, optimized for synthesis
module alu #(parameter WIDTH = 32) (
    input  [WIDTH-1:0] a,
    input  [WIDTH-1:0] b,
    input  [3:0]       alu_ctrl,
    output reg [WIDTH-1:0] alu_out,
    output              zero
);

    // ALU operation encodings (UNCHANGED)
    localparam ALU_ADD  = 4'b0000;
    localparam ALU_SUB  = 4'b0001;
    localparam ALU_AND  = 4'b0010;
    localparam ALU_OR   = 4'b0011;
    localparam ALU_XOR  = 4'b0100;
    localparam ALU_SLL  = 4'b0101;
    localparam ALU_SRL  = 4'b0110;
    localparam ALU_SRA  = 4'b0111;
    localparam ALU_SLT  = 4'b1000;
    localparam ALU_SLTU = 4'b1001;

    // OPTIMIZATION: Pre-compute signed versions (synthesis friendly)
    wire signed [WIDTH-1:0] sa = a;
    wire signed [WIDTH-1:0] sb = b;

    always @(*) begin
        case (alu_ctrl)
            ALU_ADD:  alu_out = a + b;
            ALU_SUB:  alu_out = a - b;
            ALU_AND:  alu_out = a & b;
            ALU_OR:   alu_out = a | b;
            ALU_XOR:  alu_out = a ^ b;
            ALU_SLL:  alu_out = a << b[4:0];
            ALU_SRL:  alu_out = a >> b[4:0];
            ALU_SRA:  alu_out = sa >>> b[4:0];
            ALU_SLT:  alu_out = (sa < sb) ? 32'd1 : 32'd0;
            ALU_SLTU: alu_out = (a < b) ? 32'd1 : 32'd0;  // OPTIMIZATION: Direct comparison
            default:  alu_out = {WIDTH{1'b0}};
        endcase
    end

    // OPTIMIZATION: More efficient zero detection
    assign zero = ~|alu_out;

endmodule
