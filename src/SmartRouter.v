`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 2024/12/30 10:44:16
// Design Name: 
// Module Name: SMART Router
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

module SmartRouter
#(
    parameter DataWidth = 'd32,
    parameter FifoDepth = 'd4,
    parameter VCNumber  = 'd4,
    parameter HpcMax    = 'd4,
    parameter CoreID    = 6'd1
)(
    input                                       clk, rst_n,

    input   [DataWidth-1:0]                     i_data_e, i_data_w, i_data_n, i_data_s, i_data_l,
    input   [VCNumber*$clog2(FifoDepth)-1:0]    i_credit_e, i_credit_w, i_credit_n, i_credit_s, i_credit_l,
    input   [HpcMax-1:0]                        i_hop_e, i_hop_w, i_hop_n, i_hop_s,

    output  [DataWidth-1:0]                     o_data_e, o_data_w, o_data_n, o_data_s, o_data_l,
    output  [VCNumber*$clog2(FifoDepth)-1:0]    o_credit_e, o_credit_w, o_credit_n, o_credit_s, o_credit_l,
    output                                      o_hop_e, o_hop_w, o_hop_n, o_hop_s
);

wire [DataWidth                    -1:0]      i_data_array     [0:4];
wire [HpcMax                       -1:0]      i_hop_array      [0:4];
wire [VCNumber                     -1:0]      i_available_vc   [0:4];

wire                                          bw_valid         [0:4];
wire [DataWidth                    -1:0]      bw_heads         [0:4];
wire [DataWidth                    -1:0]      bw_data          [0:4];
wire [VCNumber * $clog2(FifoDepth) -1:0]      bw_credits       [0:4];

wire [VCNumber                     -1:0]      va_next_vc       [0:4];
wire [6                            -1:0]      nrc_x_nxt_hop    [0:4];
wire [6                            -1:0]      nrc_y_nxt_hop    [0:4];

// Data of Stage 1 (Takling bypass into consideration)
wire [DataWidth                    -1:0]      s1_data          [0:4];
reg  [5                            -1:0]      s1_req           [0:4];
wire [25                           -1:0]      sa_mat;

assign i_data_array[0] = i_data_e;
assign i_data_array[1] = i_data_w;
assign i_data_array[2] = i_data_n;
assign i_data_array[3] = i_data_s;
assign i_data_array[4] = i_data_l;

assign i_hop_array[0] = i_hop_e;
assign i_hop_array[1] = i_hop_w;
assign i_hop_array[2] = i_hop_n;
assign i_hop_array[3] = i_hop_s;
assign i_hop_array[4] =       0;  // Local is zero

assign o_credit_e = bw_credits[0];
assign o_credit_w = bw_credits[1];
assign o_credit_n = bw_credits[2];
assign o_credit_s = bw_credits[3];
assign o_credit_l = bw_credits[4];

// i: direction-ewnsl
// j: virtual-channel
genvar i, j, k; 
generate
    for (j = 0; j < VCNumber; j = j + 1) begin
        assign i_available_vc[0][j] = ~(|i_credit_e[$clog2(FifoDepth)*(j+1)-1:$clog2(FifoDepth)*j]);
        assign i_available_vc[1][j] = ~(|i_credit_w[$clog2(FifoDepth)*(j+1)-1:$clog2(FifoDepth)*j]);
        assign i_available_vc[2][j] = ~(|i_credit_n[$clog2(FifoDepth)*(j+1)-1:$clog2(FifoDepth)*j]);
        assign i_available_vc[3][j] = ~(|i_credit_s[$clog2(FifoDepth)*(j+1)-1:$clog2(FifoDepth)*j]);
        assign i_available_vc[4][j] = ~(|i_credit_l[$clog2(FifoDepth)*(j+1)-1:$clog2(FifoDepth)*j]);
    end
endgenerate

// ------------------------------- Stage 1 -------------------------------

generate
    // Five Directions
    for (i = 0; i < 5; i = i + 1) begin

        // BW: Buffer Write (EWNSL) + mSA-I
        BufferWrArb #(
            .DataWidth(DataWidth), .FifoDepth(FifoDepth), 
            .VCNumber(VCNumber)
        ) BW_U (
            // Input
            .clk           ( clk             ), 
            .rst_n         ( rst_n           ), 
            .i_data        ( i_data_array[i] ), 
            .i_pop_reqs    ( 0               ), 
            // Output (No VC)
            .o_valid       ( bw_valid[i]     ), 
            .o_credits     ( bw_credits[i]   ), 
            .o_head        ( bw_heads[i]     ), 
            .o_data        ( bw_data[i]      )
        );

        // RC in Pure Logic Circuits (TODO: Update the nrc_?_nxt_hop when issue ... )
        NxtRtrComp NRC_U (
            .clk         ( clk                               ),
            .rst_n       ( rst_n                             ),
            .i_x_hop     ( i_data_array[i][13:8]             ),
            .i_y_hop     ( i_data_array[i][19:14]            ),
            .o_x_nxt_hop ( nrc_x_nxt_hop[i]                  ),
            .o_y_nxt_hop ( nrc_y_nxt_hop[i]                  )
        );

        // Bypass MUX
        assign s1_data[i] = ((~bw_valid[i]) & (|i_hop_array[i])) ? i_data_array[0] : bw_data[i];

        always @(*) begin
            if ((s1_data[i][3:0] != 4'b0) || (s1_data[i][VCNumber+19:20] == 0))
                s1_req[i] = 5'b00000;
            else if (|s1_data[i][12: 8]) 
                if (s1_data[i][13]) 
                    s1_req[i] = 5'b00001;   // E
                else
                    s1_req[i] = 5'b00010;   // W
            else if (|s1_data[i][18:14])
                if (s1_data[i][19]) 
                    s1_req[i] = 5'b00100;   // N
                else
                    s1_req[i] = 5'b01000;   // S
            else
                s1_req[i] = 5'b10000;       // L
        end
    end
endgenerate

// VA: Virtual-Channel Allocation (TODO: Update the va_next_vc when issue ... )
VcAllocNby #( 
    .VCNumber  ( VCNumber )
) VA_U (
    .clk       ( clk ), 
    .rst_n     ( rst_n ), 
    .i_credit  ( {i_available_vc[4], i_available_vc[3], i_available_vc[2], 
                  i_available_vc[1], i_available_vc[0]} ),
    .o_next_vc ( {    va_next_vc[4],     va_next_vc[3],     va_next_vc[2],
                      va_next_vc[1],     va_next_vc[0]} )
);

// ------------------------------- Stage 2 -------------------------------

// mSA-II
 SwAlloc SA_U (
     .clk          ( clk ), 
     .rst_n        ( rst_n ),
     .i_adj_mat    ( {s1_req[4], s1_req[3], s1_req[2], s1_req[1], s1_req[0]} ),
     .o_alloc_mat  ( sa_mat )
 );

// ST: Switch Traveral (P x P)
 SmartSwTrav 
 # (
     .DataWidth    ( DataWidth ),
     .VCNumber     ( VCNumber )
 ) ST_U (
     .clk          ( clk ), 
     .rst_n        ( rst_n ),
     .i_alloc_mat  ( sa_mat ),
     .i_data_e     ( s1_data[0] ), 
     .i_data_w     ( s1_data[1] ), 
     .i_data_n     ( s1_data[2] ), 
     .i_data_s     ( s1_data[3] ), 
     .i_data_l     ( s1_data[4] ),
     .o_data_e     ( o_data_e ),
     .o_data_w     ( o_data_w ),
     .o_data_n     ( o_data_n ),
     .o_data_s     ( o_data_s ),
     .o_data_l     ( o_data_l )
 );

endmodule
