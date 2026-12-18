`timescale 1ns/1ps
module tb_ram_2rw_16x32;
    reg clk, we_a, re_a, we_b, re_b;
    reg [4:0] addr_a, addr_b;
    reg [15:0] wdata_a, wdata_b;
    wire [15:0] rdata_a, rdata_b;
    integer i, errors;

    ram_2rw_16x32 dut (
        .clk(clk), .we_a(we_a), .re_a(re_a), .addr_a(addr_a), .wdata_a(wdata_a), .rdata_a(rdata_a),
        .we_b(we_b), .re_b(re_b), .addr_b(addr_b), .wdata_b(wdata_b), .rdata_b(rdata_b)
    );

    initial begin clk = 0; forever #5 clk = ~clk; end
    initial begin
        $dumpfile("ram_2rw.vcd");
        $dumpvars(0, tb_ram_2rw_16x32);
        we_a = 0; re_a = 0; addr_a = 0; wdata_a = 0;
        we_b = 0; re_b = 0; addr_b = 0; wdata_b = 0;
        errors = 0;

        for (i = 0; i < 16; i = i + 1) begin
            @(negedge clk);
            we_a = 1; addr_a = i[4:0]; wdata_a = 16'hA000 + i[15:0];
            we_b = 1; addr_b = 5'd16 + i[4:0]; wdata_b = 16'hB000 + i[15:0];
        end

        @(negedge clk);
        we_a = 0; we_b = 0; re_a = 1; re_b = 1; addr_a = 5'd3; addr_b = 5'd20;
        @(posedge clk); #1;
        if (rdata_a !== 16'hA003) begin $display("FAIL port A"); errors = errors + 1; end
        if (rdata_b !== 16'hB004) begin $display("FAIL port B"); errors = errors + 1; end

        @(negedge clk);
        re_a = 0; re_b = 0; we_a = 1; addr_a = 5'd7; wdata_a = 16'hDEAD;
        re_b = 1; addr_b = 5'd7;
        @(posedge clk); #1;
        if (rdata_b !== 16'hA007) begin $display("FAIL rw collision"); errors = errors + 1; end

        @(negedge clk);
        we_a = 0; re_b = 1; addr_b = 5'd7;
        @(posedge clk); @(posedge clk); #1;
        if (rdata_b !== 16'hDEAD) begin $display("FAIL post-write"); errors = errors + 1; end

        if (errors == 0) begin $display("PASS: tb_ram_2rw_16x32"); $finish(0); end
        else begin $display("FAIL: %0d errors", errors); $finish(1); end
    end
endmodule
