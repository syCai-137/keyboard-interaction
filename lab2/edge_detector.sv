// TITLE: edge_detector.sv
// PROJECT: Keyboard VLSI lab
// DESCRIPTION: Make sure not to use posedge/negedge on any other signal than clk

`timescale 1ns/1ps

module edge_detector (
    input logic clk,
    input logic rst,
    input logic kb_clk_sync,
    output logic edge_found
    );

    // Register to store previous value of kb_clk_sync
    logic kb_clk_prev;

    always_ff @(posedge clk) begin
        if (rst) begin
            kb_clk_prev <= 1'b1;   
            edge_found  <= 1'b0;
        end else begin
            // Detect falling edge: previous=1, current=0
            edge_found  <= (kb_clk_prev == 1'b1) && (kb_clk_sync == 1'b0);

            // Update previous value
            kb_clk_prev <= kb_clk_sync;
        end
    end

endmodule
