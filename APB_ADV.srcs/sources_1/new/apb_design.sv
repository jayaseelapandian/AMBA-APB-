`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 03/26/2026 01:37:36 AM
// Design Name: 
// Module Name: apb_design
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


module apb_design(
input logic PCLK,
input logic PRESETn,
input logic PENABLE,
input logic PSEL,
input logic PWRITE,
input logic [7:0] PADDR,
input logic [7:0] PWDATA,
output logic [7:0] PRDATA,
output logic PREADY
    );
    
logic [7:0] mem [0:255];

  always @(posedge PCLK or negedge PRESETn) begin
    if (!PRESETn) begin
      PREADY <= 0;
      PRDATA <= 0;
    end else begin
      PREADY <= 1;

      if (PSEL && PENABLE) begin
        if (PWRITE)
          mem[PADDR] <= PWDATA;
        else
          PRDATA <= mem[PADDR];
      end
    end
  end
endmodule
