module lru_memory(

    input clk,
    input rst,

    input [7:0] index,

    input lru_write,
    input lru_new_value,

    output lru_value

);

reg lru [0:255];

integer i;

assign lru_value=lru[index];

always @(posedge clk or posedge rst) begin
    if(rst) begin
        // Previous loop used the post-increment form.
        // ============================================================
        // VIVADO FIX - 2026-08-15
        // OLD IMPLEMENTATION ABOVE KEPT FOR HISTORY
        // ============================================================
        for(i=0;i<256;i=i+1) begin
            lru[i]<=0;
        end 
    end
    else if(lru_write) begin
        lru[index]<=lru_new_value;
    end

end


endmodule
