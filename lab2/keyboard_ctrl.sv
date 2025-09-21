// TITLE: keyboard_ctrl.sv
// PROJECT: Keyboard VLSI lab
// DESCRIPTION: Controller to handle the scan codes

/*`timescale 1ns/1ps

module keyboard_ctrl (
    input logic clk,
    input logic rst,
    input logic valid_code,
    input logic [7:0] scan_code_in,
    output logic [7:0] code_to_display,
    output logic [3:0] seg_en
    );
    logic [7:0] temp_E = 8'h24; 
    logic [1:0] counter;
    logic [7:0] code_prv;

    always_ff @(posedge clk or posedge rst) begin
        if (rst) begin
            code_to_display <= 8'h00;
            seg_en          <= 4'b0000;
            counter <= 2'b00;
        end 

    end

    always_comb begin 

         if (valid_code) begin

            case (scan_code_in)
                // Set-2 scan codes for numbers 1–9
                8'h16, // '1'
                8'h1E, // '2'
                8'h26, // '3'
                8'h25, // '4'
                8'h2E, // '5'
                8'h36, // '6'
                8'h3D, // '7'
                8'h3E, // '8'
                8'h46: // '9'
                begin
                    code_to_display = scan_code_in;
                   counter = counter + 1;
                end

                default: begin
                    code_to_display = temp_E;      // replace with 'E'
                    counter = counter + 1;
                end
                
            endcase

            case (counter) 
                2'b00:
                begin 
                    seg_en = 4'b1110;
                end
                2'b01:
                begin 
                    seg_en = 4'b1101;
                end
                2'b10:
                begin
                    seg_en = 4'b1011;
                end
                2'b11:
                begin 
                    seg_en = 4'b0111;
                    counter = 2'b00; 
                end
            endcase
        end
    end

endmodule
*/

/*
`timescale 1ns/1ps

module keyboard_ctrl (
    input logic clk,
    input logic rst,
    input logic valid_code,
    input logic [7:0] scan_code_in,
    output logic [7:0] code_to_display,
    output logic [3:0] seg_en
    );
    logic [7:0] temp_E = 8'h24;

// Counter for multiplexing
    logic [15:0] refresh_counter;  
    logic [1:0]  digit_select;    // selects which digit is active (0..3)

    logic [7:0] code_register [3:0];
    logic stop;
    logic shift_symbol[1:0];
    // Forward scan code only if valid
    always_ff @(posedge clk or posedge rst) begin
        if (rst) begin
            code_to_display <= '0;
            stop <= 1'b0;
           // code_register <= '0;
           // shift_symbol <= 2'b00;
        end else if (valid_code) begin
            
            case (scan_code_in) 
                8'h16, // '1'
                8'h1E, // '2'
                8'h26, // '3'
                8'h25, // '4'
                8'h2E, // '5'
                8'h36, // '6'
                8'h3D, // '7'
                8'h3E, // '8'
                8'h46: // '9'
                begin
                    code_register[0] <= scan_code_in;
                    stop <= 1'b0;
                 //code_to_display <= scan_code_in;
                end
                8'hf0:
                begin
                    stop <= 1'b1;
                end
                default : code_register[0] <= temp_E;
        
             endcase
            shift_symbol <= {shift_symbol[0],stop};
             if(shift_symbol[1]==0 && shift_symbol[0]==0)
             begin
                code_register[1]<=code_register[0];
                code_register[2]<=code_register[1]; 
                code_register[3]<=code_register[2];
             end

           end
    end
//assign code_to_display = code_register[];
    // Refresh counter
    always_ff @(posedge clk or posedge rst) begin
        if (rst)
            refresh_counter <= 16'd0;
            
        else
            refresh_counter <= refresh_counter + 1;
    end

    // Choose active digit
    always_ff @(posedge clk or posedge rst) begin
        if (rst)
            digit_select <= 2'd0;
        else
            digit_select <= refresh_counter[6:5]; // pick top bits for slower rate
    end

    // Generate seg_en (active low: 0 = ON, 1 = OFF)
    always_comb begin
        case (digit_select)
            2'd0:
            begin 
                seg_en = 4'b1110;
                 code_to_display = code_register[0];
            end
            2'd1: 
            begin
                seg_en = 4'b1101; 
                code_to_display = code_register[1];
            end
            2'd2: 
            begin 
                seg_en = 4'b1011; 
                code_to_display = code_register[2];
            end
            2'd3:
            begin
                 seg_en = 4'b0111; 
                 code_to_display = code_register[3];
            end
            default: seg_en = 4'b1111;
       endcase
    end


endmodule


*/

`timescale 1ns/1ps
module keyboard_ctrl (
    input  logic clk,
    input  logic rst,
    input  logic [7:0] scan_code_in,
    input  logic valid_code,
    output logic [7:0] code_to_display,  // Scan code to be displayed (when key released)
    output logic [3:0] seg_en      // Digit enable signals for multiplexing
);

    // Internal registers to store last three scan codes for break code detection
    logic [7:0] prev_scan_code_1;  // Most recent
    logic [7:0] prev_scan_code_2;  // Second most recent
    logic [7:0] prev_scan_code_3;  // Third most recent
    
    // Display shift register for storing multiple key releases
    logic [7:0] display_reg_0;  // Most recent (rightmost digit)
    logic [7:0] display_reg_1;
    logic [7:0] display_reg_2;
    logic [7:0] display_reg_3;  // Oldest (leftmost digit)
    logic break_detected;
    //logic [7:0] current_prev_2;
    //logic [7:0] current_prev_3;
    // Multiplexing counter
    logic [1:0] digit_selector;
    logic [19:0] refresh_counter;
    
    function logic is_valid_number(input logic [7:0] code_in);
        begin
            is_valid_number = (code_in == 8'h16) ||  // '1'
                             (code_in == 8'h1E) ||  // '2'
                             (code_in == 8'h26) ||  // '3'
                             (code_in == 8'h25) ||  // '4'
                             (code_in == 8'h2E) ||  // '5'
                             (code_in == 8'h36) ||  // '6'
                             (code_in == 8'h3D) ||  // '7'
                             (code_in == 8'h3E) ||  // '8'
                             (code_in == 8'h46);  // '9'
                             //(code_in == 8'h45);    // '0'
        end
    endfunction
    // Store last three scan codes and detect break code pattern

    always_ff @(posedge clk or posedge rst) begin 
        if (rst) begin
            prev_scan_code_1 <= 8'h00;
            prev_scan_code_2 <= 8'h00;
            prev_scan_code_3 <= 8'h00;
            display_reg_0 <= 8'h00;
            display_reg_1 <= 8'h00;
            display_reg_2 <= 8'h00;
            display_reg_3 <= 8'h00;
            refresh_counter <= 20'b0;
            digit_selector <= 2'b0;
            //code_to_display <= 8'h00;
        end else begin
            // Refresh counter for multiplexing (≈1kHz refresh rate)
            refresh_counter <= refresh_counter + 1;
            digit_selector <= refresh_counter[19:18]; 
            
            // Default: no code to display
            //code_to_display <= 8'h00;
            
            if (valid_code) begin
                // Shift the scan code history


                prev_scan_code_3 <= prev_scan_code_2;
                prev_scan_code_2 <= prev_scan_code_1;
                prev_scan_code_1 <= scan_code_in;
                        
                // Detect break code pattern: [make_code] [F0] [same_make_code]
                if (prev_scan_code_1 == 8'b11110000 && prev_scan_code_2 == scan_code_in) begin
                    //assign break_detected = prev_scan_code_1 == 8'b11110000 && prev_scan_code_2 == scan_code_in;
                    //if (prev_scan_code_3 == scan_code_in) begin
                    // Key released detected - shift the display registers
                        display_reg_3 <= display_reg_2;
                        display_reg_2 <= display_reg_1;
                        display_reg_1 <= display_reg_0;
                            
                        if (is_valid_number(scan_code_in)) begin
                        display_reg_0 <= scan_code_in;  // Store valid number
                        end else begin
                        display_reg_0 <= 8'h24;      // Store 'E' for error
                        end

                    //end
                end
            end
        end
    end
    
    // Multiplex digits - select which digit to enable
    always_comb begin
        case (digit_selector)
            2'b00: begin
                seg_en = 4'b1110;  // Enable rightmost digit (display_reg_0)
                code_to_display = display_reg_0;
            end
            2'b01: begin
                seg_en = 4'b1101;  // Enable second digit (display_reg_1)
                code_to_display = display_reg_1;
            end
            2'b10: begin
                seg_en = 4'b1011;  // Enable third digit (display_reg_2)
                code_to_display = display_reg_2;
            end
            2'b11: begin
                seg_en = 4'b0111;  // Enable leftmost digit (display_reg_3)
                code_to_display = display_reg_3;
            end
            default: begin
                seg_en = 4'b1111;  // All digits off
                code_to_display = 8'h24;
            end
        endcase
    end

endmodule