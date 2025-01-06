`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2025/01/06 18:24:32
// Design Name: 
// Module Name: Network_Line_tb
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


module Network_Line_tb();

reg  clk, rst_n;
reg  [31:0] i_flit [0:3];
wire [31:0] o_flit [0:3];

NetworkLine #(
    .DataWidth('d32),
    .FifoDepth('d4),
    .VCNumber('d4),
    .CoreNum('d4)
) UUT (
    .clk(clk),
    .rst_n(rst_n),
    .i_data_l({i_flit[3], i_flit[2], i_flit[1], i_flit[0]}),
    .o_data_l({o_flit[3], o_flit[2], o_flit[1], o_flit[0]})
);

initial begin            
    $dumpfile("wave.vcd");
    $dumpvars(0, Network_Line_tb);
end

initial begin
    clk = 0; rst_n = 1;
    i_flit[0] = 32'b0; i_flit[1] = 32'b0; 
    i_flit[2] = 32'b0; i_flit[3] = 32'b0; #7
    rst_n = 0; #20 rst_n = 1;
    // 000000 000001 -> [0000][00 00][0001] -> 001
    @(posedge clk) #0 i_flit[1] = 32'h40_4_001_0_0; #20 // Core 1 -> 3 (head)
    @(posedge clk) #0 i_flit[1] = 32'hAB_C_023_8_1; #20 // Core 1 -> 3 (body) # ABC0238
    @(posedge clk) #0 i_flit[1] = 32'hBC_D_6F1_2_1; #20 // Core 1 -> 3 (body) # BCD6F12
    @(posedge clk) #0 i_flit[1] = 32'hCD_E_6F1_2_F; #20 // Core 1 -> 3 (tail) # CDE6F12
    // 000000 100010 -> [0000][00 10][0010] -> 022
    @(posedge clk) #0 i_flit[1] = 32'h40_1_022_0_0; #20 // Core 1 -> 3 (head)
    @(posedge clk) #0 i_flit[1] = 32'hAB_C_233_8_1; #20 // Core 1 -> 3 (body) # ABC2338
    @(posedge clk) #0 i_flit[1] = 32'hBC_D_233_4_1; #20 // Core 1 -> 3 (body) # BCD2334
    @(posedge clk) #0 i_flit[1] = 32'hCD_E_233_2_F; #20 // Core 1 -> 3 (tail) # CDE2332
    @(posedge clk) #0 i_flit[1] = 32'h0; #240
    $finish(0);
end

always #10 clk = ~clk;
 
endmodule
