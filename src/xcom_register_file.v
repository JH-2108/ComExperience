module xcom_register_file (
    input wire clk,
    input wire rst_n,

    input wire write_enable,
    input wire [2:0] write_addr,
    input wire [7:0] write_data,

    input wire [2:0] read_addr_a,
    output wire [7:0] read_data_a,

    input wire [2:0] read_addr_b,
    output wire [7:0] read_data_b
);

    reg [7:0] registers [0:7];
    integer i;
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            for (i = 0; i < 8; i = i + 1)
                registers[i] <= 8'h00;
        end else begin
            if (write_enable)
                registers[write_addr] <= write_data;
        end
    end
    assign read_data_a = registers[read_addr_a];
    assign read_data_b = registers[read_addr_b];

endmodule
