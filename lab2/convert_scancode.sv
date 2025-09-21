// TITLE: convert_scancode.sv
// PROJECT: Keyboard VLSI lab
// DESCRIPTION: Implement a shift register to convert serial to parallel
// A counter to flag when the valid code is shifted in


/*`timescale 1ns/1ps

module convert_scancode (
    input  logic       clk,          // FPGA 主时钟
    input  logic       rst,        // 高电平复位
    input  logic       edge_found,    // 键盘时钟下降沿检测到时 = 1
    input  logic       serial_data, // 从键盘来的串行数据 (同步过的),kb_data_sync,异步数据

    output logic [7:0] scan_code_out,     // 输出扫描码
    output logic       valid_scan_code // 有效标志
);

    // 11 位移位寄存器: [stop][parity][d7..d0]       
    logic [10:0] shift_reg;
    logic [7:0] scan_code=8'b0;

    // 计数器 (0~10)，用于计数 11 个 bit
    logic [3:0] bit_count;

    // 移位逻辑：右移，新数据放 MSB (bit10)
    always_ff @(posedge clk) begin
        if (rst) begin
            shift_reg       <= 11'b0;
            bit_count       <= 4'b0;

        end 
 //   end

 //   always_comb begin 
            
        
//            valid_scan_code = 1'b0; // 默认无效

            if (edge_found) begin
                // 移位：新数据放 MSB
                shift_reg = {serial_data, shift_reg[10:1]};
                bit_count = bit_count + 1;
           
                if (bit_count == 4'd10) begin
                
                    scan_code = shift_reg[8:1];
                    valid_scan_code = 1'b1;
                    bit_count      = 1'b0; // 重新开始
                end 
                else begin
                    valid_scan_code = 1'b0;
                end
                
            end else begin
                valid_scan_code = 1'b0;
               // scan_code = scan_code;
                bit_count = bit_count;
                shift_reg = shift_reg;

            end
        end
    assign scan_code_out = scan_code;

endmodule
*/

`timescale 1ns/1ps

module convert_scancode (
    input  logic       clk,
    input  logic       rst,
    input  logic       edge_found,
    input  logic       serial_data,
    output logic [7:0] scan_code_out,
    output logic       valid_scan_code
);

    logic [10:0] shift_reg;
    logic [10:0] next_shift_reg;
    logic [3:0]  bit_count;
    logic [3:0]  next_bit_count;
    logic [7:0]  scan_code_reg;
    logic        next_valid;

    // Combinational next-state logic
    always_comb begin
        next_shift_reg = shift_reg;
        next_bit_count = bit_count;
        next_valid     = 1'b0;
        
        if (edge_found) begin
            next_shift_reg = {serial_data, shift_reg[10:1]};
            next_bit_count = bit_count + 1;
           
            if (bit_count == 4'd10) begin
                next_valid     = 1'b1;
                next_bit_count = 4'd0;
            end
        end
    end

    // Sequential logic
    always_ff @(posedge clk or posedge rst) begin
        if (rst) begin
            shift_reg       <= 11'b0;
            bit_count       <= 4'd0;
            scan_code_reg   <= 8'b0;
            valid_scan_code <= 1'b0;
        end else begin
            shift_reg       <= next_shift_reg;
            bit_count       <= next_bit_count;
            valid_scan_code <= next_valid;
            
            if (next_valid) begin
                scan_code_reg <= next_shift_reg[8:1];
            end
        end
    end

    assign scan_code_out = scan_code_reg;

endmodule