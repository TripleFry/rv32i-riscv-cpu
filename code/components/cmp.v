// CONSERVATIVE: Same functionality, synthesis optimization
module cmp (
    input  [31:0] a,
    input  [31:0] b,
    output        eq,
    output        lt,
    output        ltu
);

    // OPTIMIZATION: Direct assignments (synthesis friendly)
    assign eq  = (a == b);
    assign lt  = $signed(a) < $signed(b);
    assign ltu = a < b;

endmodule
