module DSP48A1(A,B,C,D,CARRYIN,M,P,CARRYOUT,CARRYOUTF,CLK,OPMODE,CEA,CEB,CEC,CECARRYIN,CED,CEM,CEOPMODE,CEP,RSTA,RSTB,RSTC,RSTCARRYIN,RSTD,RSTM,RSTOPMODE,RSTP,BCIN,BCOUT,PCIN,PCOUT);
parameter A0REG = 1'b0;        // First A input register
parameter A1REG = 1'b1;        // Second A input register  
parameter B0REG = 1'b0;        // First B input register
parameter B1REG = 1'b1;        // Second B input register
parameter CREG = 1'b1;         // C input register
parameter DREG = 1'b1;         // D input register
parameter MREG = 1'b1;         // Multiplier output register
parameter PREG = 1'b1;         // P output register
parameter CARRYINREG = 1'b1;   // Carry input register
parameter CARRYOUTREG = 1'b1;  // Carry output register
parameter OPMODEREG = 1'b1;    // OPMODE register
parameter CARRYINSEL = "OPMODE5";  // Carry input source: "OPMODE5" or "CARRYIN"
parameter B_INPUT = "DIRECT";      // B input source: "DIRECT" or "CASCADE"  
parameter RSTTYPE = "SYNC";        // Reset type: "SYNC" or "ASYNC"

// Data inputs
input [17:0] A, B, D;
input [17:0] BCIN;
input [47:0] C;
input [47:0] PCIN;
input CARRYIN;

// Control inputs
input CLK;
input [7:0] OPMODE;

// Clock enables
input CEA, CEB, CEC, CECARRYIN, CED, CEM, CEOPMODE, CEP;

// Resets  
input RSTA, RSTB, RSTC, RSTCARRYIN, RSTD, RSTM, RSTOPMODE, RSTP;

// Data outputs
output [35:0] M;
output [47:0] P, PCOUT;
output [17:0] BCOUT;
output CARRYOUT, CARRYOUTF;


// INTERNAL WIRE DECLARATIONS
// Registered data paths
wire [17:0] A_reg, B_reg, D_reg;     // First stage registers
wire [47:0] C_reg;                   // C input register
wire [17:0] B1_reg, A1_reg;          // Second stage registers

// Data path signals
wire [17:0] B1;                      // B input mux output
wire [17:0] B2;                      // Pre-adder mux output
wire [17:0] pre;                     // Pre-adder output
wire [35:0] mul, M_reg;              // Multiplier signals
wire [47:0] post, p_reg;             // Post-adder signals

wire [47:0] mux_x, mux_z;            // X and Z multiplexer outputs

// Control signals (registered OPMODE bits)
wire op4, op5, op6, op7;             // Individual OPMODE bits
wire [1:0] op10, op32;               // OPMODE bit groups

// Carry signals
wire carrcascade, CIN, COUT, carryo; // Carry chain signals


// INPUT MULTIPLEXER - B INPUT SOURCE SELECTION
// Select between direct B input or cascaded BCIN input
assign B1 = (B_INPUT == "DIRECT") ? B : BCIN;


// FIRST STAGE PIPELINE REGISTERS
// A input register stage 0
pipeline #(.RSTTYPE(RSTTYPE), .WIDTH(18)) A_reg_inst ( .in(A), .clk(CLK),  .CE(CEA), .rst(RSTA),.sel(A0REG),.mux_out(A_reg));

// B input register stage 0
pipeline #(.RSTTYPE(RSTTYPE), .WIDTH(18)) B_reg_inst (.in(B1),.clk(CLK), .CE(CEB),.rst(RSTB), .sel(B0REG),.mux_out(B_reg));

// C input register
pipeline #(.RSTTYPE(RSTTYPE), .WIDTH(48)) C_reg_inst (.in(C), .clk(CLK), .CE(CEC),.rst(RSTC), .sel(CREG),.mux_out(C_reg));

// D input register
pipeline #(.RSTTYPE(RSTTYPE), .WIDTH(18)) D_reg_inst (.in(D),.clk(CLK), .CE(CED),  .rst(RSTD), .sel(DREG),.mux_out(D_reg));


// OPMODE REGISTER PIPELINE
// Individual OPMODE bits are registered separately for optimal timing
pipeline #(.RSTTYPE(RSTTYPE), .WIDTH(1)) opmode7_reg_inst (
.in(OPMODE[7]), .clk(CLK), .CE(CEOPMODE), .rst(RSTOPMODE), 
    .sel(OPMODEREG), .mux_out(op7)
);

pipeline #(.RSTTYPE(RSTTYPE), .WIDTH(1)) opmode6_reg_inst (
    .in(OPMODE[6]), .clk(CLK), .CE(CEOPMODE), .rst(RSTOPMODE), 
    .sel(OPMODEREG), .mux_out(op6)
);

pipeline #(.RSTTYPE(RSTTYPE), .WIDTH(1)) opmode5_reg_inst (
    .in(OPMODE[5]), .clk(CLK), .CE(CEOPMODE), .rst(RSTOPMODE), 
    .sel(OPMODEREG), .mux_out(op5)
);

pipeline #(.RSTTYPE(RSTTYPE), .WIDTH(1)) opmode4_reg_inst (
    .in(OPMODE[4]), .clk(CLK), .CE(CEOPMODE), .rst(RSTOPMODE), 
    .sel(OPMODEREG), .mux_out(op4)
);

pipeline #(.RSTTYPE(RSTTYPE), .WIDTH(2)) opmode3_2_reg_inst (
    .in(OPMODE[3:2]), .clk(CLK), .CE(CEOPMODE), .rst(RSTOPMODE), 
    .sel(OPMODEREG), .mux_out(op32)
);

pipeline #(.RSTTYPE(RSTTYPE), .WIDTH(2)) opmode1_0_reg_inst (
    .in(OPMODE[1:0]), .clk(CLK), .CE(CEOPMODE), .rst(RSTOPMODE), 
    .sel(OPMODEREG), .mux_out(op10)
);


// PRE-ADDER/SUBTRACTER
// Performs D ± B operation based on OPMODE[6]
assign pre = (op6 == 1'b1) ? (D_reg - B_reg) : (D_reg + B_reg);

// Select between direct B path or pre-adder output for multiplier
assign B2 = (op4 == 1'b1) ? pre : B_reg; 

// SECOND STAGE PIPELINE REGISTERS
// B input register stage 1 (after pre-adder)
pipeline #(.RSTTYPE(RSTTYPE), .WIDTH(18)) B1_reg_inst (.in(B2),.clk(CLK), .CE(CEB), .rst(RSTB), .sel(B1REG),.mux_out(B1_reg));

// B cascade output connection
assign BCOUT = B1_reg;

// A input register stage 1  
pipeline #(.RSTTYPE(RSTTYPE), .WIDTH(18)) A1_reg_inst (.in(A_reg),.clk(CLK), .CE(CEA), .rst(RSTA), .sel(A1REG),.mux_out(A1_reg));


// 18x18 MULTIPLIER
assign mul = B1_reg * A1_reg;

// Multiplier output register
pipeline #(.RSTTYPE(RSTTYPE), .WIDTH(36)) mul_reg_inst (.in(mul),.clk(CLK), .CE(CEM), .rst(RSTM), .sel(MREG),.mux_out(M_reg));

// Direct multiplier output to FPGA logic
assign M = M_reg;

// DATA PATH MULTIPLEXERS
// X Multiplexer - selects first operand for post-adder
assign mux_x = (op10 == 2'b00) ? 48'b0 :
               (op10 == 2'b01) ? {12'b0 , M} :  // Sign extend multiplier output
               (op10 == 2'b10) ? PCOUT :  {D[11:0], A[17:0], B[17:0]} ;

// Z Multiplexer - selects second operand for post-adder  
assign mux_z = (op32 == 2'b00) ? 48'b0 :
               (op32 == 2'b01) ? PCIN :
               (op32 == 2'b10) ? PCOUT :  
               (op32 == 2'b11) ? C_reg : 48'b0;   

// CARRY INPUT LOGIC
assign carrcascade = (CARRYINSEL == "OPMODE5") ? op5 : CARRYIN;

// Carry input register
pipeline #(.RSTTYPE(RSTTYPE), .WIDTH(1)) carry (.in(carrcascade),.clk(CLK), .CE(CECARRYIN), .rst(RSTCARRYIN), .sel(CARRYINREG), .mux_out(CIN));

// POST-ADDER/SUBTRACTER
assign {COUT, post} = (op7 == 1'b1) ? (mux_z - (mux_x + CIN)) : (mux_x + mux_z + CIN);

// OUTPUT REGISTERS AND ASSIGNMENTS
// Carry output register
pipeline #(.RSTTYPE(RSTTYPE), .WIDTH(1)) carry_out_inst (.in(COUT),.clk(CLK), .CE(CECARRYIN), .rst(RSTCARRYIN), .sel(CARRYOUTREG),.mux_out(carryo));

// Carry outputs (both cascade and FPGA fabric)
assign CARRYOUTF = carryo;  // To FPGA logic
assign CARRYOUT = carryo;   // To cascade chain

// P output register
pipeline #(.RSTTYPE(RSTTYPE), .WIDTH(48)) post_reg_inst (.in(post),.clk(CLK), .CE(CEP), .rst(RSTP), .sel(PREG),.mux_out(p_reg));

// Primary and cascade outputs
assign P = p_reg;       // Primary output to FPGA logic
assign PCOUT = p_reg;   // Cascade output to downstream DSP

endmodule