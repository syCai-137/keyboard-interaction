// TITLE: binary_to_sgd.sv
// PROJECT: Keyboard VLSI lab
// DESCRIPTION: Simple look-up table

`timescale 1ns/1ps

module binary_to_sg (
    input logic [3:0] binary_in,
    output logic [7:0] sev_seg
    );
always_comb begin
        case (binary_in)
            4'b0000: sev_seg = 8'b1100_0000; // 0
            4'b0001: sev_seg = 8'b1111_1001; // 1
            4'b0010: sev_seg = 8'b1010_0100; // 2
            4'b0011: sev_seg = 8'b1011_0000; // 3
            4'b0100: sev_seg = 8'b1001_1001; // 4
            4'b0101: sev_seg = 8'b1001_0010; // 5
            4'b0110: sev_seg = 8'b1000_0010; // 6
            4'b0111: sev_seg = 8'b1111_1000; // 7
            4'b1000: sev_seg = 8'b1000_0000; // 8
            4'b1001: sev_seg = 8'b1001_0000; // 9
            4'b1110: sev_seg = 8'b1000_0110; // E
            default: sev_seg = 8'b1111_1111; // blank (all off)
        endcase
    end
endmodule
