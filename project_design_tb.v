// Neil Acker, Salem Al Hadrusi, Lance Farrell
// Created/modified: 2026-11-12. ECE 4680 Project.
// Compilation: Successful; Elaboration: Successful; Simulation: Simulates correctly.
`timescale 1ns/1ps module cpu_tb;
reg clock = 0; 
wire [31:0] PC, IR, ALUOut, MDR, A, B, reg8; 
CPU cpu1(clock, PC, IR, ALUOut, MDR, A, B, reg8); 
always #10 clock = ~clock; 
initial begin #1980; 
$finish; 
end 
endmodule