// CONSERVATIVE: Same logic, synthesis optimization
module branch_unit (
    input  [2:0] funct3,
    input        equal,
    input        less,
    input        lessu,
    output reg   take_branch
);

    // OPTIMIZATION: Use single always block for better synthesis
    always @(*) begin
        case (funct3)
            3'b000: take_branch = equal;    // BEQ
            3'b001: take_branch = ~equal;   // BNE
            3'b100: take_branch = less;     // BLT
            3'b101: take_branch = ~less;    // BGE
            3'b110: take_branch = lessu;    // BLTU
            3'b111: take_branch = ~lessu;   // BGEU
            default: take_branch = 1'b0;
        endcase
    end

endmodule
