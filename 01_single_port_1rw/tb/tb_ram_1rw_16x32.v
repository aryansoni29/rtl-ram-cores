`timescale 1ns/1ps

module tb_ram_1rw_16x32;
    reg         clk;
    reg         we;
    reg         re;
    reg  [4:0]  addr;
    reg  [15:0] wdata;
    wire [15:0] rdata;

    reg [15:0] ref_mem [0:31];
    integer i;
    integer errors;

    ram_1rw_16x32 dut (
        .clk   (clk),
        .we    (we),
        .re    (re),
        .addr  (addr),
        .wdata (wdata),
        .rdata (rdata)
    );

    initial begin
        clk = 1'b0;
        forever #5 clk = ~clk;
    end

    initial begin
        $dumpfile("ram_1rw.vcd");
        $dumpvars(0, tb_ram_1rw_16x32);

        we = 1'b0;
        re = 1'b0;
        addr = 5'd0;
        wdata = 16'h0000;
        errors = 0;

        for (i = 0; i < 32; i = i + 1) begin
            ref_mem[i] = 16'h0000;
        end

        // 1. Write all 32 addresses
        for (i = 0; i < 32; i = i + 1) begin
            @(negedge clk);
            addr       = i[4:0];
            wdata      = 16'hA000 + i[15:0];
            we         = 1'b1;
            re         = 1'b0;
            ref_mem[i] = wdata;
        end

        // 2. Read back and check (1-cycle registered read latency)
        @(negedge clk);
        we   = 1'b0;
        re   = 1'b1;
        addr = 5'd0;
        for (i = 0; i < 32; i = i + 1) begin
            @(posedge clk);
            #1;
            if (rdata !== ref_mem[i]) begin
                $display("FAIL at addr %0d: got %h, expected %h", i, rdata, ref_mem[i]);
                errors = errors + 1;
            end
            @(negedge clk);
            addr = (i < 31) ? (i[4:0] + 5'd1) : 5'd0;
        end

        // 3. Simultaneous write + read on addr 5 (expects old value)
        @(negedge clk);
        addr  = 5'd5;
        wdata = 16'hDEAD;
        we    = 1'b1;
        re    = 1'b1;
        @(posedge clk);
        #1;
        if (rdata !== 16'hA005) begin
            $display("FAIL collision check: got %h, expected A005", rdata);
            errors = errors + 1;
        end
        ref_mem[5] = 16'hDEAD;

        // 4. Verify updated value on next read
        @(negedge clk);
        we   = 1'b0;
        re   = 1'b1;
        addr = 5'd5;
        @(posedge clk);
        #1;
        if (rdata !== 16'hDEAD) begin
            $display("FAIL post-write check: got %h, expected DEAD", rdata);
            errors = errors + 1;
        end

        @(negedge clk);
        re = 1'b0;

        if (errors == 0) begin
            $display("PASS: tb_ram_1rw_16x32");
            $finish(0);
        end else begin
            $display("FAIL: %0d errors", errors);
            $finish(1);
        end
    end
endmodule
