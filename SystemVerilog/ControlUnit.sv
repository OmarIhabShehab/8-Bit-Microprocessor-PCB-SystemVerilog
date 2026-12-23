`timescale 1ns/1ps

// Hardwired control for the multi-cycle ARM-1.
// Every instruction runs through the ring-counter states T0..T5:
//   T0 fetch (IR <- M[PC]), T1 PC <- PC + 1, T2.. execute.
module ControlUnit (
    input  logic [3:0] opcode,
    input  logic [5:0] T,
    input  logic reset,

    output logic Cp,
    output logic MAR_sel,
    output logic WE,
    output logic Li,
    output logic LB,
    output logic LA,
    output logic Su,
    output logic Lo,
    output logic HALT
);

// Instruction set (same encoding as the Logisim design and the report)
localparam logic [3:0] OP_LDA = 4'b0000;
localparam logic [3:0] OP_ADD = 4'b0001;
localparam logic [3:0] OP_SUB = 4'b0010;
localparam logic [3:0] OP_STR = 4'b0101;
localparam logic [3:0] OP_OUT = 4'b1110;
localparam logic [3:0] OP_HLT = 4'b1111;

always_comb begin

    // ===== DEFAULT VALUES =====
    Cp = 0;
    MAR_sel = 0;
    WE = 0;
    Li = 0;
    LB = 0;
    LA = 0;
    Su = 0;
    Lo = 0;
    HALT = 0;

    if (!reset) begin

        // FETCH
        if (T[0]) Li = 1;
        if (T[1]) Cp = 1;

        // EXECUTE
        // MAR_sel must stay high until the cycle that uses the memory (T3),
        // otherwise the address falls back to PC and the next instruction
        // byte is read (or overwritten) instead of the operand.
        case (opcode)

            OP_LDA: begin
                if (T[2] || T[3]) MAR_sel = 1;
                if (T[3]) LA = 1;
            end

            OP_ADD, OP_SUB: begin
                if (T[2] || T[3]) MAR_sel = 1;
                if (T[3]) LB = 1;
                if (T[4]) begin
                    Su = (opcode == OP_SUB);
                    LA = 1;
                end
            end

            OP_STR: begin
                if (T[2] || T[3]) MAR_sel = 1;
                if (T[3]) WE = 1;
            end

            OP_OUT: begin
                if (T[2]) Lo = 1;
            end

            // HALT also freezes the ring counter, so the CPU stays in T2
            OP_HLT: begin
                if (T[2]) HALT = 1;
            end

            default: ; // undefined opcodes do nothing

        endcase
    end
end

endmodule
