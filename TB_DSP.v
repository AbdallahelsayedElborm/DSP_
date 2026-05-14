module TB_DSP (   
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
   reg clk;
   reg CEA,CEB,CEC,CECARRYIN,CED,CEM,CEOPMODE,CEP;//clock enable
   reg RSTA,RSTB,RSTC,RSTCARRYIN,RSTD,RSTM,RSTOPMODE,RSTP;//Reset Input Ports
   reg [17:0]A;//input to multiplier
   reg [17:0]B;
   reg [17:0]D;//data input to pre-adder/subtracter.
   reg [47:0]C,PCIN;//48-bit data input to post-adder/subtracter.
   reg CARRYIN;//carry input to the post-adder/subtracter
   reg [7:0]OPMODE;
   reg [17:0]BCIN;
   wire [17:0]BCOUT;
   wire [35:0]M;//depend on MREG
   wire [47:0]P,PCOUT;
   wire CARRYOUT,CARRYOUTF;
//DUT
DSP_top uut(A,B,C,D,CARRYIN,CEA,CEB,CEC,CECARRYIN,CED,CEM,CEOPMODE,CEP,BCIN,
                RSTA,RSTB,RSTC,RSTCARRYIN,RSTD,RSTM,RSTOPMODE,RSTP,
                BCOUT,PCIN,PCOUT,OPMODE,clk,CARRYOUT,CARRYOUTF,P,M
);
//clock
initial begin
    clk=0;
    forever begin
        #1clk=~clk;
    end

end
integer i=0;
initial begin

    //test REST
     RSTA=1;RSTB=1;RSTC=1;RSTCARRYIN=1;RSTD=1;RSTM=1;RSTOPMODE=1;RSTP =1;
     CEM=0;CEA=1;CEB=1;CEC=1;CECARRYIN=1;CED=1;CEOPMODE=1;CEP=1;

    A=20; B=10; C=350; D=25;OPMODE=8'b11011101;
    PCIN=500;
    BCIN=20;
   @(negedge clk);

   //rst
   if ((M!=0)||(P!=0)||(BCOUT!=0)&&(PCOUT!=0)||(CARRYOUTF!=0)||(CARRYOUT!=0)) begin //if all out not equal zero print error
    $display("Error");
    $stop;
   end
//path 1
    RSTA=0;RSTB=0;RSTC=0;RSTCARRYIN=0;RSTD=0;RSTM=0;RSTOPMODE=0;RSTP =0;
    CEM=1;
    A=20; B=10; C=350; D=25;OPMODE=8'b11011101;
    PCIN=$random ;
    BCIN=$random ;
    CARRYIN=$random ;
   
    repeat(4) @(negedge clk);

   if ((M!='h12c)||(P!='h32)||(BCOUT!='hf)||(PCOUT!='h32)||(CARRYOUTF!=0)||(CARRYOUT!=0)) begin 
    $display("Error M=%d ,P=%d ,BCOUT=%d , PCOUT=%d ,CARRYOUTF=%d ,CARRYOUT=%d ",M,P,BCOUT,PCOUT,CARRYOUTF,CARRYOUT);
      $stop;

   end 


//path 2
   A=20; B=10; C=350; D=25;OPMODE=8'b00010000;
    PCIN=$random ;
    BCIN=$random ;
    CARRYIN=$random ;
    repeat(3) @(negedge clk);

  if ((M!='h2bc)||(P!=0)||(BCOUT!='h23)||(PCOUT!=0)||(CARRYOUTF!=0)||(CARRYOUT!=0)) begin 
        $display("Error M=%d ,P=%d ,BCOUT=%d , PCOUT=%d ,CARRYOUTF=%d ,CARRYOUT=%d ",M,P,BCOUT,PCOUT,CARRYOUTF,CARRYOUT);
        $stop;
   end 
    //path 3
      A=20; B=10; C=350; D=25;OPMODE=8'b00001010;
    PCIN=$random ;
    BCIN=$random ;
    CARRYIN=$random ;
    repeat(3) @(negedge clk);

  if ((M!='hc8)||(P!=0)||(BCOUT!='ha)||(PCOUT!=0)||(CARRYOUTF!=0)||(CARRYOUT!=0)) begin 
        $display("Error M=%d ,P=%d ,BCOUT=%d , PCOUT=%d ,CARRYOUTF=%d ,CARRYOUT=%d ",M,P,BCOUT,PCOUT,CARRYOUTF,CARRYOUT);
$stop;
   end  //path 4
      A=5; B=6; C=350; D=25;OPMODE=8'b10100111;
    PCIN=3000 ;
    BCIN=$random ;
    CARRYIN=$random ;
    repeat(3) @(negedge clk);

  if ((M!='h1e)||(P!='hfe6fffec0bb1)||(BCOUT!='h6)||(PCOUT!='hfe6fffec0bb1)||(CARRYOUTF!=1)||(CARRYOUT!=1)) begin 
      $display("Error M=%d ,P=%d ,BCOUT=%d , PCOUT=%d ,CARRYOUTF=%d ,CARRYOUT=%d ",M,P,BCOUT,PCOUT,CARRYOUTF,CARRYOUT);
$stop;
   end 
    
       $stop;

end

endmodule //TB_DSP