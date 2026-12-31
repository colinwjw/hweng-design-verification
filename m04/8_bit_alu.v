module alu (
    input wire          clk,
    input wire          rst_n,
    input wire [7:0]    a,
    input wire [7:0]    b,
    input wire [2:0]    sel,
    output reg [7:0]    result,
    output reg          zero,
    output reg          carry,
    output reg          overflow
);

    localparam ADD  = 3'b000;
    localparam SUB  = 3'b001;
    localparam AND  = 3'b010;
    localparam OR   = 3'b011;
    localparam XOR  = 3'b100;
    localparam SLT  = 3'b101;

    // combinational logic
    reg [7:0] result_c;
    reg [8:0] carry_c, overflow_c;

    always @(*) begin
        carry_c    = 1'b0;
        overflow_c = 1'b0;

        case (sel)
            ADD: begin 
                {carry_c, result_c} = a + b;
                overflow_c = (a[7] ^ result_c[7]) & (b[7] ^ result_c[7]);
            end
            SUB: begin 
                {carry_c, result_c} = a - b;
                overflow_c = (a[7] ^ b[7]) & (a[7] ^ result_c[7]);
            end
            AND: result_c = a & b;
            OR:  result_c  = a | b;
            XOR: result_c = a ^ b;
            SLT: result_c = {7'b0, ($signed(a) < $signed(b))};
            default: result = 8'b0;
        endcase
    end

    wire zero_c     = (result_c == 8'b0);

    // output register (sequential)
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            result   <= 8'b0;
            zero     <= 1'b0;
            carry    <= 1'b0;
            overflow <= 1'b0;
        end else begin
            result   <= result_c;
            zero     <= zero_c;
            carry    <= carry_c;
            overflow <= overflow_c;
        end
    end

endmodule