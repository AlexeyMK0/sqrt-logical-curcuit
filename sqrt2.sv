// `include "AdditionalCircuits/IsSpecial.sv"
// `include "AdditionalCircuits/AddImaginaryOne.sv"
// `include "AdditionalCircuits/Parser.sv"

module sqrt2(
    inout   wire[15:0] IO_DATA,
    output  wire IS_NAN,
    output  wire IS_PINF,
    output  wire IS_NINF,
    output  wire RESULT,
    input   wire CLK,
    input   wire ENABLE
    );
    
    // reg [3:0] cnt;
    // reg next_is_first_tick;
    // reg is_first_tick;
    // reg is_norm;
    // reg[15:0] input_num;
    // reg[15:0] result_num;
    // reg end_of_calc;

    reg isNull;
    reg isNeg;
    reg isNan;
    reg isOk;
    reg isPinf;
    // IsSpecial specialCases(.bits(input_num), .is_null(isNull), .is_nan(isNan), .is_neg(isNeg), .is_pinf(isPinf), .is_ok(isOk));

    reg[23:0] mant;
    reg[5:0] exp;
    reg sign;
    reg[15:0] input_num;
    reg[15:0] result_num;
    reg [7:0] cnt;
    reg [7:0] iter_cnt;
    reg end_of_calc;
    reg is_norm;
    wire is_first_tick;
    wire is_first_tick_iter;

    reg[23:0] cur_rem;
    reg[23:0] cur_res;

    // wire parsed_sign;
    // wire[9:0] parsed_mant;
    // wire[4:0] parsed_exp;
    // Parser parser(.bits(input_num), .sign(parsed_sign), .mant(parsed_mant), .exp(parsed_exp));

    // wire[23:0] mant_img;
    // wire[4:0] exp_img;
    // AddImaginaryOne addImg(.exp_in(parsed_exp), .mant_in(parsed_mant), .exp(exp_img), .mant(mant_img));

    assign IS_NAN  = ~is_first_tick && isNan;
    assign IS_PINF = ~is_first_tick && isPinf;
    assign IS_NINF = 0;
    assign RESULT  = ((isOk && end_of_calc) || (~isOk && ~is_first_tick)) && ENABLE;
    assign IO_DATA = result_num;

    assign is_first_tick = cnt == 0;
    assign is_first_tick_iter = iter_cnt == 0;
    // always @(IO_DATA) begin
    //     $display("IO_DATA = %h", IO_DATA);
    // end
    // always @(posedge CLK) begin
    //     $display("IN posedge CLK time:%t", $time);
    //     next_is_first_tick = 0;
    // end
    // always @(negedge CLK) begin
    //     $display("IN negedge CLK time:%t", $time);
    //     is_first_tick = next_is_first_tick;
    // end
    reg is_inf;
    reg is_nan;
    always @(posedge ENABLE) begin
        // $display("IN posedge ENABLE time:%t", $time);
        result_num = 'hzzzz;
        // next_is_first_tick = 1;
        cnt = 0;
        iter_cnt = 0;
        // is_norm = 0;
        end_of_calc = 0;
        is_norm = 0;
        // is_first_tick = 1;
        // input_num = IO_DATA;
        input_num = IO_DATA;
        exp  = 0;
        exp[4:0]  = IO_DATA[14:10];
        sign      = IO_DATA[15];
        mant = 0;
        mant[9:0] = IO_DATA[9:0];
        isNull = IO_DATA[14:0] == 0;
        isNeg = (~isNull) && (sign == 1);
        is_inf = ((exp == 'h1f) && (mant == 0));
        is_nan = (exp == 'h1f) && (mant != 0);
        isNan = isNeg || is_nan;
        isPinf = (~sign) && (is_inf);
        isOk   = ~(isNull || isNeg || isNan || isPinf);
        if (exp != 0) begin
            mant[10] = 1;
        end else begin
            exp = exp + 1;
        end
        // $display("mant: %h", mant);
        // $display("exp: %h", exp);
        // $display("sign: %h", sign);
        // make: clear values
    end
    // always @(posedge RESULT) begin
    // end
    // always @(input_num) begin
    //     $display("input_num changed: %h", input_num);
    // end
    always @(negedge is_first_tick) begin
        // $display("is first tick -- %b", is_first_tick);
        if (~isOk) begin
            if (isNeg) begin
                // $display("is neg");
                result_num = 'hfe00;
            end else if (isNan) begin
                // $display("is nan");
                result_num = input_num;
                result_num[9] = 1;
            end else begin
                // $display("isNull: %b", isNull);
                // $display("isPinf: %b", isPinf);
                // $display("isNan: %b", isNan);
                // $display("is_first_tick: %b", is_first_tick);
                // $display("just print number%h\t%b", input_num, input_num > 'h7c00);
                result_num = input_num;
            end
        end
    end

    always @(posedge CLK) begin
        if (~isOk) begin
            // $display("isOk: %b", isOk);
            if (~is_first_tick) begin
            end
        end else if (is_first_tick) begin
            
        end else if (~is_norm) begin
            if (mant[10]) begin
                if (exp[0] == 0) begin
                    mant = mant << 1;
                end
                if (exp < 'hf) begin
                    // $display("In f - exp expression, exp: %h", exp);
                    // $display("Inverted exp last bit: %b", ~exp[0]);
                    // plus because somehow exp[0] is signed 1-bit number
                    exp = 'hf - (('hf - exp) >> 1) + ~exp[0];

                end else begin
                    exp = 'hf + ((exp - 'hf) >> 1);
                end
                // $display("SET RESULT Exp = %h", exp);

                is_norm = 1;
            end else begin
                mant = mant << 1;
                exp = exp - 1;
            end
        end else if (~end_of_calc) begin
            if (is_first_tick_iter) begin
                cur_rem = 0;
                cur_res = 0;
                iter_cnt = iter_cnt + 1;
            end if (iter_cnt > 'hb) begin
                result_num[15] = sign;
                result_num[14:10] = exp[4:0];
                result_num[9:0]   = cur_res[9:0];
                end_of_calc = 1;
                // $display("set result num: %h", result_num);
            end else begin
                reg[23:0] cur_sub;
                cur_rem = (cur_rem << 2) + mant[11:10];
                mant = mant << 2;
                cur_sub = (cur_res << 2) + 1;
                if (cur_rem < cur_sub) begin
                    cur_res = (cur_res << 1);
                end else begin
                    cur_res = (cur_res << 1) + 1;
                    cur_rem = cur_rem - cur_sub;
                end
                result_num[15] = sign;
                result_num[14:10] = exp[4:0];
                result_num[9:0]   = cur_res[9:0];
                // $display("set result num: %h", result_num);
                iter_cnt = iter_cnt + 1;
            end
        end
        cnt = cnt + 1;
    end
    always @(iter_cnt) begin
        // $display("Changing iter cnt: %d", iter_cnt);
    end
    always @(mant) begin
        // $display("mant = %h", mant);
        // $display("exp = %h", exp);
        // $display("cur_rem k= %h", cur_rem);
        // $display("cur_res = %b", cur_res);
    end
endmodule
