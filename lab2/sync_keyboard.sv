// TITLE: sync_keyboard.sv
// PROJECT: Keyboard VLSI lab
// DESCRIPTION: Synchronize keyboard clock and data to system clock

`timescale 1ns/1ps

module sync_keyboard (
    input logic clk,
    input logic kb_clk,
    input logic kb_data,
    output logic kb_clk_sync,
    output logic kb_data_sync
    );
    // Internal registers for 2-stage synchronizer
    logic kb_clk_ff1, kb_clk_ff2;
    logic kb_data_ff1, kb_data_ff2;

    always_ff @(posedge clk) begin
        kb_clk_ff1  <= kb_clk;
        kb_data_ff1 <= kb_data;

        kb_clk_ff2  <= kb_clk_ff1;
        kb_data_ff2 <= kb_data_ff1;
    end

    // Assign synchronized signals to outputs
    assign kb_clk_sync  = kb_clk_ff2;
    assign kb_data_sync = kb_data_ff2;

endmodule
