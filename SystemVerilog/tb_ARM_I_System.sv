`timescale 1ns/1ps

// Runs two complete programs on the CPU and checks the results.
module ARM_I_TB();

    logic clk;
    logic reset;
    logic [7:0] out_display;

    // Debug signals
    logic [7:0] dbg_pc, dbg_ir, dbg_ac, dbg_b, dbg_alu, dbg_mem_out, dbg_addr;
    logic [5:0] dbg_T;
    logic dbg_halt, dbg_lb, dbg_la, dbg_li, dbg_we;

    integer pass_count, fail_count;

    ARM_I_Top uut (
        .clk(clk),
        .reset(reset),
        .out_display(out_display),
        .dbg_pc(dbg_pc),
        .dbg_ir(dbg_ir),
        .dbg_ac(dbg_ac),
        .dbg_b(dbg_b),
        .dbg_alu(dbg_alu),
        .dbg_T(dbg_T),
        .dbg_halt(dbg_halt),
        .dbg_mem_out(dbg_mem_out),
        .dbg_lb(dbg_lb),
        .dbg_la(dbg_la),
        .dbg_li(dbg_li),
        .dbg_we(dbg_we),
        .dbg_addr(dbg_addr)
    );

    always #5 clk = ~clk;

    initial begin
        pass_count = 0;
        fail_count = 0;
        clk = 0;
        reset = 1;

        // Program 1 is preloaded by Memory.sv: LDA 9, ADD A, STR B, OUT, HLT
        // Reset is released while clk is low.
        $display("=== PROGRAM 1: 5 + 3 ===");
        #23 reset = 0;
        repeat (40) @(posedge clk);
        #1 check_program(8'd8);

        // Program 2: same program with SUB in place of ADD.
        // Reset is released while clk is high.
        $display("=== PROGRAM 2: 5 - 3 ===");
        reset = 1;
        uut.mem.RAM[1]  = 8'h2A;  // SUB A
        uut.mem.RAM[11] = 8'd0;
        #20 reset = 0;
        repeat (40) @(posedge clk);
        #1 check_program(8'd2);

        // The CPU must stay halted
        repeat (100) @(posedge clk);
        #1 check_program(8'd2);

        $display("=== SIMULATION COMPLETED ===");
        $display("PASS=%0d FAIL=%0d", pass_count, fail_count);
        if (fail_count == 0)
            $display("ALL TESTS PASSED");
        else
            $display("SOME TESTS FAILED");
        $stop;
    end

    task check_program(input [7:0] result);
        check_value("OUT", result, out_display);
        check_value("AC", result, dbg_ac);
        check_value("RAM[0B]", result, uut.mem.RAM[11]);
        check_value("PC", 8'd5, dbg_pc);
        check_value("HALT", 8'd1, {7'b0, dbg_halt});
    endtask

    task check_value(input string name, input [7:0] expected, input [7:0] actual);
        if (expected === actual) begin
            $display("PASS: %s = %0d", name, actual);
            pass_count++;
        end else begin
            $display("FAIL: %s (exp=%0d got=%0d)", name, expected, actual);
            fail_count++;
        end
    endtask

    // Detailed monitor with all debug signals
    initial begin
        $monitor("T=%0t | PC=%0h | IR=%0h | AC=%0d | B=%0d | ALU=%0d | MEM_OUT=%0d | ADDR=%0h | T=%b | LB=%b | LA=%b | LI=%b | WE=%b | HALT=%b | OUT=%0d",
                 $time, dbg_pc, dbg_ir, dbg_ac, dbg_b, dbg_alu, dbg_mem_out, dbg_addr, dbg_T,
                 dbg_lb, dbg_la, dbg_li, dbg_we, dbg_halt, out_display);
    end

    initial begin
        $dumpfile("ARM_I_Top.vcd");
        $dumpvars(0, ARM_I_TB);
    end

endmodule
