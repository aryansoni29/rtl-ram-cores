`timescale 1ns/1ps
module tb_ram_1r1w_16x32;
    reg clk, we, re;
    reg [4:0] waddr, raddr;
    reg [15:0] wdata;
    wire [15:0] rdata;
    reg [15:0] ref_mem [0:31];
    integer i, errors;

    ram_1r1w_16x32 dut (
        .clk(clk), .we(we), .waddr(waddr), .wdata(wdata),
        .re(re), .raddr(raddr), .rdata(rdata)
    );

    initial begin clk = 0; forever #5 clk = ~clk; end
    initial begin
        $dumpfile("ram_1r1w.vcd");
        $dumpvars(0, tb_ram_1r1w_16x32);
        we = 0; re = 0; waddr = 0; wdata = 0; raddr = 0; errors = 0;
        for (i = 0; i < 32; i = i + 1) ref_mem[i] = 16'h0000;

        for (i = 0; i < 32; i = i + 1) begin
            @(negedge clk);
            we = 1; waddr = i[4:0]; wdata = 16'hB000 + i[15:0];
            ref_mem[i] = wdata;
        end

        @(negedge clk);
        we = 0; re = 1; raddr = 5'd10;
        @(posedge clk); #1;
        if (rdata !== 16'hB00A) begin $display("FAIL read"); errors = errors + 1; end

        @(negedge clk);
        we = 1; waddr = 5'd10; wdata = 16'hCAFE; re = 1; raddr = 5'd10;
        @(posedge clk); #1;
        if (rdata !== 16'hB00A) begin $display("FAIL collision"); errors = errors + 1; end
        ref_mem[10] = 16'hCAFE;

        @(negedge clk);
        we = 0; raddr = 5'd10;
        @(posedge clk); @(posedge clk); #1;
        if (rdata !== 16'hCAFE) begin $display("FAIL post-write"); errors = errors + 1; end

        if (errors == 0) begin $display("PASS: tb_ram_1r1w_16x32"); $finish(0); end
        else begin $display("FAIL: %0d errors", errors); $finish(1); end
    end
endmodule
