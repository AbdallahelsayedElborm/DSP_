module pipelines (clk,rst,EN,in,out
    
);
parameter REG=1;
parameter RSTTYPE="SYNC";
parameter WIDTH=18;

input clk,rst,EN;
input [WIDTH-1:0]in;
output [WIDTH-1:0]out;

reg [WIDTH-1:0]out_reg;
assign out = REG?out_reg:in;//
generate
if (RSTTYPE=="SYNC") begin
    
    always @(posedge clk ) begin
        if (rst) begin
            out_reg<=0;
        end
        else begin
                out_reg<=in;
        end
    end 
    end
else begin
  if (RSTTYPE=="ASYNC") begin

    always @(posedge clk or posedge rst ) begin
        if (rst) begin
            out_reg<=0;
        end
        else begin
            
                out_reg<=in;
            
        end
    end 
  end 
end   
endgenerate
endmodule //pipelines