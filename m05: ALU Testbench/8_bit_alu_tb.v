`timescale 1ns/1ps

module alu_tb;

    // signals
    reg         clk;
    reg         rst_n;
    reg [7:0]   a, b;
    reg [2:0]   sel;
    wire [7:0]  result;
    wire        zero, carry, overflow;

    // Opcodes
    localparam ADD = 3'b000;
    localparam SUB = 3'b001;
    localparam AND = 3'b010;
    localparam OR  = 3'b011;
    localparam XOR = 3'b100;
    localparam SLT = 3'b101;

    // Scoreboard
    integer pass_count = 0;
    integer fail_count = 0;

    // dut
    alu dut (
        .clk     (clk),
        .rst_n   (rst_n),
        .a       (a),
        .b       (b),
        .sel     (sel),
        .result  (result),
        .zero    (zero),
        .carry   (carry),
        .overflow (overflow)
    );

    // clock setup (10 ns period)
    initial clk = 1'b0;
    always #5 clk = ~clk;

    // waveform dump
    initial begin
        $dumpfile("8_bit_alu.vcd");
        $dumpvars(0, alu_tb);
    end

    // expected values, filled in by the model
    reg [7:0] exp_r;
    reg       exp_z, exp_c, exp_v;  // expected zero, expected carry, expected overflow
    integer   ua, ub, sa, sb;       // unsigned, signed

    // reference model
        task model(input [2:0] op, input [7:0] x, input [7:0] y);
        begin
            ua = x;           ub = y;            // 0 to 255
            sa = $signed(x);  sb = $signed(y);   // -128 to 127
            exp_r = 8'd0;  exp_c = 1'b0;  exp_v = 1'b0;

            case (op)
                ADD: begin
                    exp_r = ua + ub;
                    exp_c = (ua + ub > 255);
                    exp_v = (sa + sb > 127) || (sa + sb < -128);
                end
                SUB: begin
                    exp_r = ua - ub;
                    exp_c = (ua < ub);
                    exp_v = (sa - sb > 127) || (sa - sb < -128);
                end
                AND: exp_r = x & y;
                OR:  exp_r = x | y;
                XOR: exp_r = x ^ y;
                SLT: exp_r = (sa < sb);

                default: exp_r = 8'd0;
            endcase

            exp_z = (exp_r == 8'd0);
        end
    endtask
    
    // drive one operation, wait for the clock, compare
    task check(input [2:0] op, input [7:0] x, input [7:0] y);
        begin
            @(negedge clk);
            sel = op;  a = x;  b = y;
            model(op, x, y);

            @(posedge clk);
            #1;
            if ({result, zero, carry, overflow} === {exp_r, exp_z, exp_c, exp_v})
                pass_count = pass_count + 1;
            else begin
                fail_count = fail_count + 1;
                $display("FAIL t=%0t sel=%b a=%h b=%h | got r=%h z=%b c=%b v=%b | exp r=%h z=%b c=%b v=%b",
                         $time, op, x, y, result, zero, carry, overflow,
                         exp_r, exp_z, exp_c, exp_v);
            end
        end
    endtask
     
    // test sequence
    initial begin
        // reset: outputs should all be 0
        rst_n = 1'b0;  a = 8'hFF;  b = 8'h01;  sel = ADD;
        repeat (2) @(posedge clk);
        #1;
        if ({result, zero, carry, overflow} === 11'd0)
            pass_count = pass_count + 1;
        else begin
            fail_count = fail_count + 1;
            $display("FAIL reset: outputs not 0");
        end
        @(negedge clk) rst_n = 1'b1;

        // directed ADD cases      expected:  r  z c v
        check(ADD, 8'h00, 8'h00);  //         00 1 0 0
        check(ADD, 8'hFF, 8'h01);  //         00 1 1 0
        check(ADD, 8'h7F, 8'h01);  //         80 0 0 1
        check(ADD, 8'h80, 8'h80);  //         00 1 1 1
        // directed SUB cases                        
        check(SUB, 8'h05, 8'h05);  //         00 1 0 0
        check(SUB, 8'h01, 8'h02);  //         FF 0 1 0
        check(SUB, 8'h80, 8'h01);  //         7F 0 0 1
        // directed AND case
        check(AND, 8'hF0, 8'h3C);  //         30 0 0 0
        check(AND, 8'hAA, 8'h55);  //         00 1 0 0
        // directed OR case
        check(OR, 8'hF0, 8'h0F);   //         FF 0 0 0
        check(OR, 8'h00, 8'h00);   //         00 1 0 0
        // directed XOR case
        check(XOR, 8'hFF, 8'h0F);  //         F0 0 0 0
        check(XOR, 8'hA5, 8'hA5);  //         00 1 0 0
        // directed SLT case
        check(SLT, 8'hFF, 8'h01);  //         01 0 0 0
        check(SLT, 8'h01, 8'hFF);  //         00 1 0 0
        check(SLT, 8'h05, 8'h05);  //         00 1 0 0
        check(SLT, 8'h80, 8'h7F);  //         01 1 0 0
        check(SLT, 8'h7F, 8'h80);  //         00 1 0 0

        $display("PASS: %0d FAIL: %0d", pass_count, fail_count);
        $finish;
    end

endmodule