module xcom_alu (
    input wire [3:0] opcode,
    input wire [7:0] operand_a,
    input wire [7:0] operand_b,
    output reg [7:0] result,
    output reg carry_flag,
    output reg zero_flag,
    output reg negative_flag,
    output reg overflow_flag
);
    reg [8:0] temp_result;
    reg [15:0] multiply_result;
    always @(*) begin
        result        = 8'h00;
        temp_result   = 9'h000;
        multiply_result = 16'h0000;
        carry_flag    = 1'b0;
        zero_flag     = 1'b0;
        negative_flag = 1'b0;
        overflow_flag = 1'b0;
        case (opcode)
            4'h0: begin
                temp_result = {1'b0, operand_a} +
                              {1'b0, operand_b};

                result = temp_result[7:0];
                carry_flag = temp_result[8];
                overflow_flag =
                    (~(operand_a[7] ^ operand_b[7])) &
                    (result[7] ^ operand_a[7]);
            end
            4'h1: begin
                temp_result = {1'b0, operand_a} -
                              {1'b0, operand_b};
                result = temp_result[7:0];
                carry_flag = (operand_a >= operand_b);
                overflow_flag =
                    (operand_a[7] ^ operand_b[7]) &
                    (result[7] ^ operand_a[7]);
            end
            4'h2: begin
                result = operand_a & operand_b;
            end
            4'h3: begin
                result = operand_a | operand_b;
            end
            4'h4: begin
                result = operand_a ^ operand_b;
            end
            4'h5: begin
                result = ~operand_a;
            end
            4'h6: begin
                result = operand_a << 1;
                carry_flag = operand_a[7];
            end

            4'h7: begin
                result = operand_a >> 1;
                carry_flag = operand_a[0];
            end
            4'h8: begin
                temp_result = {1'b0, operand_a} -
                              {1'b0, operand_b};

                result = temp_result[7:0];

                carry_flag = (operand_a >= operand_b);
                overflow_flag =
                    (operand_a[7] ^ operand_b[7]) &
                    (result[7] ^ operand_a[7]);
            end
            4'h9: begin
                temp_result = {1'b0, operand_a} + 9'd1;
                result = temp_result[7:0];
                carry_flag = temp_result[8];

                overflow_flag =
                    (operand_a == 8'h7F);
            end
            4'hA: begin
                result = operand_a - 8'd1;
                carry_flag = (operand_a != 8'h00);

                overflow_flag =
                    (operand_a == 8'h80);
            end
            4'hB: begin
                result = operand_a;
            end
            4'hC: begin
                multiply_result = operand_a * operand_b;
                result = multiply_result[7:0];
                carry_flag =
                    |multiply_result[15:8];
            end
            default: begin
                result = 8'h00;
            end
        endcase
        zero_flag = (result == 8'h00);
        negative_flag = result[7];
    end
endmodule
