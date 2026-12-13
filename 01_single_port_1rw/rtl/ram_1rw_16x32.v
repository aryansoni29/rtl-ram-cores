`timescale 1ns/1ps

module ram_1rw_16x32 (
    input  wire        clk,
    input  wire        we,
    input  wire        re,
    input  wire [4:0]  addr,
    input  wire [15:0] wdata,
    output reg  [15:0] rdata
);
    reg [15:0] mem [0:31];
    integer i;

    initial begin
        for (i = 0; i < 32; i = i + 1) mem[i] = 16'h0000;
        rdata = 16'h0000;
    end

    always @(posedge clk) begin
        if (we) mem[addr] <= wdata;
        if (re) rdata     <= mem[addr];
    end
endmodule
