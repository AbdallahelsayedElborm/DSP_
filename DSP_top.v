module DSP_top (A,B,C,D,CARRYIN,CEA,CEB,CEC,CECARRYIN,CED,CEM,CEOPMODE,CEP,BCIN,
                RSTA,RSTB,RSTC,RSTCARRYIN,RSTD,RSTM,RSTOPMODE,RSTP,
                BCOUT,PCIN,PCOUT,OPMODE,clk,CARRYOUT,CARRYOUTF,P,M
);
    parameter A0REG=0;//pipelin A0
    parameter A1REG=1;//pipelin A1
    parameter B0REG=0; //pipelin B0 
    parameter B1REG=1;//pipelin B1
    parameter CREG=1;//The number defines the number of pipeline stages.
    parameter DREG=1;
    parameter MREG=1;
    parameter PREG=1;
    parameter CARRYINREG=1;
    parameter CARRYOUTREG=1;
    parameter OPMODEREG =1;
    parameter CARRYINSEL="OPMODE5";// OR take (CARRYIN)  
    parameter B_INPUT="DIRECT";// or (CASCADE)
    parameter RSTTYPE="SYNC";//OR (ASYNC)

//==========================================================================================
    input clk;
    input CEA,CEB,CEC,CECARRYIN,CED,CEM,CEOPMODE,CEP;//clock enable
    input RSTA,RSTB,RSTC,RSTCARRYIN,RSTD,RSTM,RSTOPMODE,RSTP;//Reset Input Ports
    input [17:0]A;//input to multiplier
    input [17:0]B;
    input [17:0]D;//data input to pre-adder/subtracter.
    input [47:0]C,PCIN;//48-bit data input to post-adder/subtracter.
    input CARRYIN;//carry input to the post-adder/subtracter
    input [7:0]OPMODE;
    input [17:0]BCIN;
    output [17:0]BCOUT;
    output [35:0]M;//depend on MREG
    output [47:0]P,PCOUT;
    output CARRYOUT,CARRYOUTF;

reg  [47:0]out_mux_Z,out_mux_X;
wire [7:0]OPMODE_REG;
wire [17:0]B_reg,D_out_reg,B_out_reg,out_A_S_1_reg,A1_out_reg,A0_out_reg,B1_OUT_REG,out_mux_OP4;//out of rgester D
wire [47:0]C_out_reg,out_A_S_2_reg;
wire [35:0]out_multiplier_reg,out_M_REG,M_buf;//
wire mux_out_reg,carr_out_reg,CARRY_O_ADDER;

pipelines #(.REG(DREG),.RSTTYPE(RSTTYPE),.WIDTH(18))       UUT_D(.clk(clk),.rst(RSTD),.EN(CED),.in(D),.out(D_out_reg));
pipelines #(.REG(B0REG),.RSTTYPE(RSTTYPE),.WIDTH(18))      UUT_B0(.clk(clk),.rst(RSTB),.EN(CEB),.in(B_reg),.out(B_out_reg));
pipelines #(.REG(A0REG),.RSTTYPE(RSTTYPE),.WIDTH(18))      UUT_A0(.clk(clk),.rst(RSTA),.EN(CEA),.in(A),.out(A0_out_reg));
pipelines #(.REG(B1REG),.RSTTYPE(RSTTYPE),.WIDTH(18))      UUT_B1(.clk(clk),.rst(RSTB),.EN(CEB),.in(out_mux_OP4),.out(B1_OUT_REG));
pipelines #(.REG(CREG),.RSTTYPE(RSTTYPE),.WIDTH(48))       UUT_C(.clk(clk),.rst(RSTC),.EN(CEC),.in(C),.out(C_out_reg));
pipelines #(.REG(A1REG),.RSTTYPE(RSTTYPE),.WIDTH(18))      UUT_A1(.clk(clk),.rst(RSTA),.EN(CEA),.in(A0_out_reg),.out(A1_out_reg));
pipelines #(.REG(MREG),.RSTTYPE(RSTTYPE),.WIDTH(36))       UUT_M(.clk(clk),.rst(RSTM),.EN(CEM),.in(out_multiplier_reg),.out(out_M_REG));
pipelines #(.REG(PREG),.RSTTYPE(RSTTYPE),.WIDTH(48))       UUT_p(.clk(clk),.rst(RSTP),.EN(CEP),.in(out_A_S_2_reg),.out(P)); 
pipelines #(.REG(CARRYINREG),.RSTTYPE(RSTTYPE),.WIDTH(1))  UUT_Carr_in(.clk(clk),.rst(RSTCARRYIN),.EN(CECARRYIN),.in(mux_out_reg),.out(carr_out_reg));
pipelines #(.REG(CARRYOUTREG),.RSTTYPE(RSTTYPE),.WIDTH(1)) UUT_Carr_out(.clk(clk),.rst(RSTCARRYIN),.EN(CECARRYIN),.in(CARRY_O_ADDER),.out(CARRYOUT));
pipelines #(.REG(OPMODEREG),.RSTTYPE(RSTTYPE),.WIDTH(8))   UUT_OP(.clk(clk),.rst(RSTOPMODE),.EN(CEOPMODE),.in(OPMODE),.out(OPMODE_REG));



assign {CARRY_O_ADDER,out_A_S_2_reg}= (OPMODE_REG[7]==1)?(out_mux_Z-(out_mux_X+carr_out_reg)):(out_mux_X+out_mux_Z+carr_out_reg) ; 
assign mux_out_reg= CARRYINSEL==("OPMODE5")?OPMODE_REG[5]:CARRYINSEL==("CARRYIN")?CARRYIN:1'b0;// mux carry 
assign out_mux_OP4 = OPMODE_REG[4]?out_A_S_1_reg:B_out_reg;
assign out_A_S_1_reg= (OPMODE_REG[6]==1)?(D-B):(D+B);//if op[6]==1 D-A
assign BCOUT=B1_OUT_REG;
assign CARRYOUTF=CARRYOUT;
assign M_buf=out_M_REG;
assign PCOUT=P;
assign B_reg=(B_INPUT=="DIRECT")?B:(B_INPUT=="CASCADE")?BCIN:0;
assign out_multiplier_reg= B1_OUT_REG* A1_out_reg; 
assign M=~(~M_buf);
    always @(*) begin
        case (OPMODE_REG[1:0])
            2'b00: begin
              out_mux_X=0;  
            end
             2'b01: begin
               out_mux_X=out_M_REG; 
            end
             2'b10: begin
                out_mux_X=PCOUT;
            end
             2'b11: begin
               out_mux_X={D_out_reg[11:0],A1_out_reg,B1_OUT_REG} ; 
            end 
           default :out_mux_X=0; 
        endcase


    end
      always @(*) begin
        case (OPMODE_REG[3:2])
            2'b00: begin
              out_mux_Z=0;  
            end
             2'b01: begin
               out_mux_Z=PCIN; 
            end
             2'b10: begin
                out_mux_Z=P;
            end
             2'b11: begin
               out_mux_Z=C_out_reg ; 
            end 
           default :out_mux_Z=0; 
        endcase


         
    end

endmodule //DSP_top