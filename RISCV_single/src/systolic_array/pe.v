module pe(
    input [7:0] a_in,
    input [7:0] b_in,
    output reg [7:0] a_out,
    output reg [7:0] b_out,
    output reg [17:0] partial_sum,
    input clk,
    input rst,
    input clear          // NEW: per-operation accumulator reset, separate from global rst
);

always @(posedge clk or posedge rst) begin
    if(rst) begin
        a_out<=0;
        b_out<=0;
        partial_sum<=0;
    end
    else if(clear) begin                    // NEW: zero the accumulator at the start of each new SMAT
        partial_sum <= 0;
        a_out <= a_in;                       // keep normal shift behavior for a_out/b_out
        b_out <= b_in;
    end
    else begin
        a_out<=a_in;
        b_out<=b_in;
        partial_sum <= partial_sum + (a_in*b_in);
    end
end

endmodule