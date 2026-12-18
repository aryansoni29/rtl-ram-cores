`timescale 1ns/1ps

module ram_2rw_16x32 (
    input  wire        clk,
    input  wire        we_a,
    input  wire        re_a,
    input  wire [4:0]  addr_a,
    input  wire [15:0] wdata_a,
    output reg  [15:0] rdata_a,
    input  wire        we_b,
    input  wire        re_b,
    input  wire [4:0]  addr_b,
    input  wire [15:0] wdata_b,
    output reg  [15:0] rdata_b
);
    reg [15:0] mem [0:31];
    integer i;

    initial begin
        for (i = 0; i < 32; i = i + 1) mem[i] = 16'h0000;
        rdata_a = 16'h0000;
        rdata_b = 16'h0000;
    end

    always @(posedge clk) begin
        if (we_a) mem[addr_a] <= wdata_a;
        if (re_a) rdata_a     <= mem[addr_a];
    end

    always @(posedge clk) begin
        if (we_b) mem[addr_b] <= wdata_b;
        if (re_b) rdata_b     <= mem[addr_b];
    end
endmodule
