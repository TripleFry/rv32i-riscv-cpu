// OPTIMIZED: Efficient immediate extension with reduced logic
module imm_extend(
    input  [31:0]     instr,
    input  [2:0]      immsrc,
    output reg [31:0] immext
);

    // Pre-extract common bit fields
    wire sign = instr[31];
    wire [11:0] i_bits = instr[31:20];
    wire [4:0] shamt = instr[24:20]; // For shift operations
    
    always @(*) begin
        case(immsrc)
            3'b000: begin // I-type
                if (instr[6:0] == 7'b0010011 && (instr[14:12] == 3'b001 || instr[14:12] == 3'b101))
                    immext = {27'b0, shamt}; // Shift immediate
                else
                    immext = {{20{sign}}, i_bits}; // Normal I-immediate
            end
            3'b001: immext = {{20{sign}}, instr[31:25], instr[11:7]};        // S-type
            3'b010: immext = {{19{sign}}, sign, instr[7], instr[30:25], instr[11:8], 1'b0}; // B-type
            3'b011: immext = {{11{sign}}, sign, instr[19:12], instr[20], instr[30:21], 1'b0}; // J-type
            3'b100: immext = {instr[31:12], 12'b0};                          // U-type
            default: immext = 32'b0;
        endcase
    end

endmodule
