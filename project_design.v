// Neil Acker, Salem Al Hadrusi, Lance Farrell
// Created/modified: 2026-11-12. ECE 4680 Project.
// Compilation: Successful; Elaboration: Successful; Simulation: Simulates correctly.
`timescale 1ns/1ps
module CPU (clock,PC, IR, ALUOut, MDR, A, B, reg8);
	parameter R_FORMAT = 6'b000000;
	parameter LW  	   = 6'b100011;
	parameter SW  	   = 6'b101011;
	parameter BEQ 	   = 6'b000100;
	// other opcodes go here
	//....
	
	input clock;  //the clock is an external input
	//Make these datapath registers available outside the module in order to do the testing
	output PC, IR, ALUOut, MDR, A, B;
	reg[31:0] PC, IR, ALUOut, MDR, A, B;

	
	// The architecturally visible registers and scratch registers for implementation
	reg [31:0] Regs[0:31], Memory [0:1023];
	reg [2:0] state; // processor state
	wire [5:0] opcode; //use to get opcode easily
	wire [31:0] SignExtend, PCOffset; //used to get sign extended offset field
	
	assign opcode = IR[31:26]; //opcode is upper 6 bits
		//sign extension of lower 16-bits of instruction
	assign SignExtend = {{16{IR[15]}},IR[15:0]}; 
	assign PCOffset = SignExtend << 2; //PC offset is shifted
	
	
	
	output wire [31:0] reg8; //output reg 7 for testing
	assign reg8 = Regs[8]; //output reg 8 (i.e. $t0)
parameter ADDI=6'd8, BNE=6'd5, LWA=6'd60, SWA=6'd61;
// LWA: R layout, opcode60; rd = Memory[rs/4] + rt.
// SWA: I layout, opcode61; Memory[rt/4] = rs + signed imm.
// No branch delay slots. Byte addresses, word-aligned accesses.
integer i;
initial begin
 PC=8; state=1; IR=0; A=0; B=0; MDR=0; ALUOut=0;
 for(i=0;i<31;i=i+1) Regs[i]=0;
 for(i=0;i<1024;i=i+1) Memory[i]=0;
 Memory[64]=32'd12; // data at byte256, later overwritten by sw
 Memory[2]=32'h20080100; // PC=8: addi $t0,$zero,256
 Memory[3]=32'h20090007; // PC=12: addi $t1,$zero,7
 Memory[4]=32'h200afffd; // PC=16: addi $t2,$zero,-3
 Memory[5]=32'h012a5820; // PC=20: add $t3,$t1,$t2
 Memory[6]=32'h01496022; // PC=24: sub $t4,$t2,$t1
 Memory[7]=32'had0b0000; // PC=28: sw $t3,0($t0)
 Memory[8]=32'h8d0d0000; // PC=32: lw $t5,0($t0)
 Memory[9]=32'h11ab0001; // PC=36: beq $t5,$t3,1
 Memory[10]=32'h20140063; // PC=40: addi $s4,$zero,99
 Memory[11]=32'h15ab0001; // PC=44: bne $t5,$t3,1
 Memory[12]=32'h200e0001; // PC=48: addi $t6,$zero,1
 Memory[13]=32'h152a0001; // PC=52: bne $t1,$t2,1
 Memory[14]=32'h20140063; // PC=56: addi $s4,$zero,99
 Memory[15]=32'h112a0001; // PC=60: beq $t1,$t2,1
 Memory[16]=32'h21ce0001; // PC=64: addi $t6,$t6,1
 Memory[17]=32'hf10a7800; // PC=68: lwa $t7,$t0,$t2
 Memory[18]=32'hf528fff7; // PC=72: swa $t0,$t1,-9
 Memory[19]=32'h8d100000; // PC=76: lw $s0,0($t0)
 Memory[20]=32'hf10b8800; // PC=80: lwa $s1,$t0,$t3
 Memory[21]=32'h20120002; // PC=84: addi $s2,$zero,2
 Memory[22]=32'h2252ffff; // PC=88: addi $s2,$s2,-1
 Memory[23]=32'h1640fffe; // PC=92: bne $s2,$zero,-2
 Memory[24]=32'h20000005; // PC=96: addi $zero,$zero,5
 Memory[25]=32'had110004; // PC=100: sw $s1,4($t0)
 Memory[26]=32'h8d130004; // PC=104: lw $s3,4($t0)
end
// Mealy control: actions depend on state AND decoded instruction.
always @(posedge clock) begin
 Regs[0]<=0;
 case(state)
 1: begin // Fetch and increment PC in parallel.
  IR<=Memory[PC>>2]; PC<=PC+4; state<=2;
 end
 2: begin // Read registers and calculate branch target in parallel.
  A<=Regs[IR[25:21]]; B<=Regs[IR[20:16]];
  ALUOut<=PC+PCOffset; state<=3;
 end
 3: begin
  state<=4;
  case(opcode)
   R_FORMAT: case(IR[5:0])
    32: ALUOut<=A+B;
    34: ALUOut<=A-B;
    default: begin $display("Unsupported funct"); $finish; end
   endcase
   LW,SW,ADDI,SWA: ALUOut<=A+SignExtend;
   BEQ,BNE: begin
    if((opcode==BEQ && A==B)||(opcode==BNE && A!=B)) PC<=ALUOut;
    state<=1;
   end
   LWA: MDR<=Memory[A>>2]; // Read before the next cycle's add.
   default: begin $display("Unsupported opcode"); $finish; end
  endcase
 end
 4: begin
  state<=1;
  case(opcode)
   R_FORMAT: if(IR[15:11]!=0) Regs[IR[15:11]]<=ALUOut;
   ADDI: if(IR[20:16]!=0) Regs[IR[20:16]]<=ALUOut;
   SW: Memory[ALUOut>>2]<=B;
   SWA: Memory[B>>2]<=ALUOut; // rt is address, rs+imm is data.
   LW: begin MDR<=Memory[ALUOut>>2]; state<=5; end
   LWA: begin ALUOut<=MDR+B; state<=5; end
   default: begin $display("Invalid state4"); $finish; end
  endcase
 end
 5: begin
  if(opcode==LW && IR[20:16]!=0) Regs[IR[20:16]]<=MDR;
  if(opcode==LWA && IR[15:11]!=0) Regs[IR[15:11]]<=ALUOut;
  state<=1;
 end
 default: begin $display("Invalid state"); $finish; end
 endcase
end
endmodule
