`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2024/12/30 11:08:12
// Design Name: 
// Module Name: Next Route Compute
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


module NxtRtrComp
(
    // - Hop [5] 0/1 : -/+
    // - Hop [4:0]   : num
    input        clk, rst_n,
    input  [5:0] i_x_hop,
    input  [5:0] i_y_hop,
    output [5:0] o_x_nxt_hop,
    output [5:0] o_y_nxt_hop

);

reg  [5:0] reg_x_nxt_hop, reg_y_nxt_hop;

always @(posedge clk) begin
    if (~rst_n) begin
        reg_x_nxt_hop <= 0;
        reg_y_nxt_hop <= 0;
    end else begin
        if ( | i_x_hop[4:0] ) begin
            reg_x_nxt_hop <= i_x_hop - 1;
            reg_y_nxt_hop <= i_y_hop;
        end else if ( | i_y_hop[4:0] ) begin
            reg_x_nxt_hop <= i_x_hop;
            reg_y_nxt_hop <= i_y_hop - 1;
        end else begin
            reg_x_nxt_hop <= i_x_hop;
            reg_y_nxt_hop <= i_y_hop;
        end
    end
end

assign o_x_nxt_hop = reg_x_nxt_hop;
assign o_y_nxt_hop = reg_y_nxt_hop;

endmodule