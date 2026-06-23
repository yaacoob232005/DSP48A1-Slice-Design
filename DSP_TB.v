module DSP48A1_tb();
reg [17:0] A, B, D;
reg [47:0] C, PCIN;
reg [17:0] BCIN;
reg CARRYIN, CLK, CEA, CEB, CEC, CECARRYIN, CED, CEM, CEOPMODE, CEP;
reg RSTA, RSTB, RSTC, RSTCARRYIN, RSTD, RSTM, RSTOPMODE, RSTP;
reg [7:0] OPMODE;
wire [35:0] M;
wire [47:0] P, PCOUT;
wire [17:0] BCOUT;
wire CARRYOUT, CARRYOUTF;
reg [47:0] P_EXPECTED , PCOUT_EXPECTED;
reg [35:0] M_EXPECTED;
reg [17:0] BCOUT_EXPECTED;
reg CARRYOUT_EXPECTED;
DSP48A1 uut ( .A(A), .B(B), .C(C), .D(D),  .CARRYIN(CARRYIN), .CLK(CLK),  .CEA(CEA), .CEB(CEB), .CEC(CEC), 
            .CECARRYIN(CECARRYIN), .CED(CED), .CEM(CEM), .CEOPMODE(CEOPMODE),  .CEP(CEP),  .RSTA(RSTA), .RSTB(RSTB), 
             .RSTC(RSTC), .RSTCARRYIN(RSTCARRYIN),  .RSTD(RSTD), .RSTM(RSTM), .RSTOPMODE(RSTOPMODE), .RSTP(RSTP),.BCIN(BCIN)
             .OPMODE(OPMODE), .M(M),  .P(P), .PCOUT(PCOUT),.BCOUT(BCOUT),.CARRYOUT(CARRYOUT),.CARRYOUTF(CARRYOUTF),.PCIN(PCIN)
            );
            
integer i;                
initial begin
    CLK=0;
    forever 
    #5 CLK=~CLK;
end
initial begin 
    RSTA=1; RSTB=1; RSTC=1; RSTCARRYIN=1; RSTD=1; RSTM=1; RSTOPMODE=1; RSTP=1;
    CEA=0;CEB=0;CEC=0; CECARRYIN=0; CED=0; CEM=0; CEOPMODE=0; CEP=0;
    for(i=0;i<100;i=i+1)begin 
        A=$random;
        B=$random;
        C=$random;
        D=$random;
        PCIN=$random;
        CARRYIN=$random;
        OPMODE=$random;
        BCIN=$random;
         P_EXPECTED=0;
         PCOUT_EXPECTED=0;
         M_EXPECTED=0;
         BCOUT_EXPECTED=0;
         CARRYOUT_EXPECTED=0;
        @(negedge CLK);
        if(P != P_EXPECTED && PCOUT!= PCOUT_EXPECTED && M!= M_EXPECTED && BCOUT!= BCOUT_EXPECTED && CARRYOUT!= CARRYOUT_EXPECTED && CARRYOUTF != CARRYOUT_EXPECTED) begin
            $display("path 0 failed");
            $stop;
        end 
        end
    RSTA=0; RSTB=0; RSTC=0; RSTCARRYIN=0; RSTD=0; RSTM=0; RSTOPMODE=0; RSTP=0;
    CEA=1; CEB=1; CEC=1; CECARRYIN=1; CED=1; CEM=1; CEOPMODE=1; CEP=1;
    OPMODE = 8'b11011101;
    A = 18'h14;
    B = 18'hA;
    C= 48'h15E;
    D = 18'h19;
     
    for(i=0;i<100;i=i+1)begin 
        PCIN=$random;
         CARRYIN=$random;
          BCIN=$random;
        P_EXPECTED=48'h32;
        PCOUT_EXPECTED=48'h32;
         M_EXPECTED=36'h12c;
         BCOUT_EXPECTED=18'hf;
         CARRYOUT_EXPECTED=0;
        repeat(4) @(negedge CLK);
        if(P != P_EXPECTED && PCOUT!= PCOUT_EXPECTED && M!= M_EXPECTED && BCOUT!= BCOUT_EXPECTED && CARRYOUT!= CARRYOUT_EXPECTED && CARRYOUTF != CARRYOUT_EXPECTED) begin
            $display("path 1 failed");
            $stop;
        end
        end
   RSTA=0; RSTB=0; RSTC=0; RSTCARRYIN=0; RSTD=0; RSTM=0; RSTOPMODE=0; RSTP=0;
   CEA=1; CEB=1; CEC=1; CECARRYIN=1; CED=1; CEM=1; CEOPMODE=1; CEP=1;
    OPMODE = 8'b00010000;
    A = 18'h14;
    B = 18'hA;
    C= 48'h15E;
    D = 18'h19;
    
    for(i=0;i<100;i=i+1)begin     
        PCIN=$random;
        BCIN=$random;
         CARRYIN=$random;
        P_EXPECTED=48'h0;
        PCOUT_EXPECTED=48'h0;
         M_EXPECTED=36'h2bc;
         BCOUT_EXPECTED=18'h23;
         CARRYOUT_EXPECTED=0;
        repeat(3) @(negedge CLK);
        if(P != P_EXPECTED && PCOUT!= PCOUT_EXPECTED && M!= M_EXPECTED && BCOUT!= BCOUT_EXPECTED && CARRYOUT!= CARRYOUT_EXPECTED && CARRYOUTF != CARRYOUT_EXPECTED) begin
            $display("path 2 failed");
            $stop;
        end
        end
    RSTA=0; RSTB=0; RSTC=0; RSTCARRYIN=0; RSTD=0; RSTM=0; RSTOPMODE=0; RSTP=0;
    CEA=1; CEB=1; CEC=1; CECARRYIN=1; CED=1; CEM=1; CEOPMODE=1; CEP=1;
    OPMODE = 8'b00001010;
     A = 18'h14;
    B = 18'hA;
    C= 48'h15E;
    D = 18'h19;
     
    for(i=0;i<100;i=i+1)begin     
        PCIN=$random;
         CARRYIN=$random;
        BCIN=$random;
        P_EXPECTED=PCOUT_EXPECTED;
         M_EXPECTED=36'hc8;
         BCOUT_EXPECTED=18'ha;
         CARRYOUT_EXPECTED=0;
        repeat(3) @(negedge CLK);
        if(P != P_EXPECTED && PCOUT!= PCOUT_EXPECTED && M!= M_EXPECTED && BCOUT!= BCOUT_EXPECTED && CARRYOUT!= CARRYOUT_EXPECTED && CARRYOUTF != CARRYOUT_EXPECTED) begin
            $display("path 3 failed");
            $stop;
        end
        end
         RSTA=0; RSTB=0; RSTC=0; RSTCARRYIN=0; RSTD=0; RSTM=0; RSTOPMODE=0; RSTP=0;
         CEA=1; CEB=1; CEC=1; CECARRYIN=1; CED=1; CEM=1; CEOPMODE=1; CEP=1;
    OPMODE = 8'b10100111;
     A = 18'h5;
    B = 18'h6;
    C= 48'h15E;
    D = 18'h19;
    PCIN=48'hbb8;
    
    for(i=0;i<100;i=i+1)begin     
        BCIN=$random;
         CARRYIN=$random;
         P_EXPECTED=48'hfe6fffec0bb1;
        PCOUT_EXPECTED=48'hfe6fffec0bb1;
         M_EXPECTED=36'h1e;
         BCOUT_EXPECTED=18'h6;
         CARRYOUT_EXPECTED=1;
        repeat(3) @(negedge CLK);
         if(P != P_EXPECTED && PCOUT!= PCOUT_EXPECTED && M!= M_EXPECTED && BCOUT!= BCOUT_EXPECTED && CARRYOUT!= CARRYOUT_EXPECTED && CARRYOUTF != CARRYOUT_EXPECTED) begin
            $display("path 4 failed");
            $stop;
        end
        end
end
endmodule