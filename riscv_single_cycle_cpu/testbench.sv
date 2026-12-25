module testbench;
    logic clk, rst;

    riscv_single_cycle dut (.clk(clk), .rst(rst));

    always #5 clk = ~clk;

    initial begin
        $dumpfile("dump.vcd");
        $dumpvars(0, testbench);

        clk = 0;
        rst = 1;
        #10 rst = 0;

        repeat (8) @(posedge clk);
        #1;
        for (int i = 1; i <= 7; i++)
            $display("x%0d = %0d", i, dut.u_rf.regs[i]);
        $display("RAM[4] = %0d", dut.u_dmem.ram[1]);
        $finish;
    end

    always @(negedge clk)
        if (!rst)
            $display("t=%0t pc=%0d komut=%h alu=%0d pc_src=%b", $time, dut.pc, dut.instruction, dut.alu_result, dut.pc_src);
endmodule
