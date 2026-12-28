Multicycle MIPS Processor in Verilog
WSU · ECE 4680 · Final Project
Neil Acker, Salem Al-Hadrusi, and Lance Farrell

Youtube video Link: [https://youtu.be/Dr7V1zoHFgA?si=alRWW1d7OJui2AOk](URL) 

We built a 32-bit multicycle processor in Verilog that runs seven MIPS instructions and two custom instructions. An FSM controls the datapath and takes three to five clock cycles per instruction. The processor has 32 registers and shares 4 KB of memory between instructions and data.

Supported instructions:

Arithmetic	ADD, SUB, ADDI

Memory	LW, SW

Conditional branches	BEQ, BNE

Our two custom instructions combine memory access with addition.
- LWA rd, rs, rt loads a word from the address in rs, adds the value in rt, and writes the result to rd.
- SWA rt, rs, imm adds a signed immediate to the value in rs and stores the result at the address in rt.
Simulation in Cadence
Compile project_design.v (CPU and test program) and project_design_tb.v (clock and testbench). Select cpu_tb as the top-level module and run the simulation. The testbench generates a 20 ns clock and stops after 1,980 ns.

Inspect the waveforms to check the results manually. For example, the program stores 4 at byte address 256. The first LWA adds −3 to that word, so $t7 should become 1. The next SWA writes 7 − 9 = −2 to the same address, which the following LW reads into $s0.
