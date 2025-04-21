module sqrt2(
    inout   wire[15:0] IO_DATA,
    output  wire IS_NAN,
    output  wire IS_PINF,
    output  wire IS_NINF,
    output  wire RESULT,
    input   wire CLK,
    input   wire ENABLE
    );

    reg isNull;
    reg isNeg;
    reg isNan;
    reg isOk;
    reg isPinf;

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

    assign IS_NAN  = ~is_first_tick && isNan;
    assign IS_PINF = ~is_first_tick && isPinf;
    assign IS_NINF = 0;
    assign RESULT  = ((isOk && end_of_calc) || (~isOk && ~is_first_tick)) && ENABLE;
    assign IO_DATA = result_num;

    assign is_first_tick = cnt == 0;
    assign is_first_tick_iter = iter_cnt == 0;
    reg is_inf;
    reg is_nan;
    always @(posedge ENABLE) begin
        result_num = 'hzzzz;
        cnt         = 0;
        iter_cnt    = 0;
        end_of_calc = 0;
        is_norm     = 0;
        input_num   = IO_DATA;
        exp         = 0;
        exp[4:0]    = IO_DATA[14:10];
        sign        = IO_DATA[15];
        mant        = 0;
        mant[9:0]   = IO_DATA[9:0];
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
    end
    always @(negedge is_first_tick) begin
        if (~isOk) begin
            if (isNeg) begin
                result_num = 'hfe00;
            end else if (isNan) begin
                result_num = input_num;
                // making nan quiet
                result_num[9] = 1;
            end else begin
                result_num = input_num;
            end
        end
    end

    reg is_even;
    always @(posedge CLK) begin
        if (~isOk) begin
            if (~is_first_tick) begin
            end
        end else if (is_first_tick) begin
        end else if (~is_norm) begin
            if (mant[10]) begin
                if (exp[0] == 0) begin
                    mant = mant << 1;
                end
                if (exp < 'hf) begin
                    is_even = (exp[0] == 0);
                    exp = 'hf - (('hf - exp) >> 1) - is_even;
                end else begin
                    exp = 'hf + ((exp - 'hf) >> 1);
                end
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
                iter_cnt = iter_cnt + 1;
            end
        end
        cnt = cnt + 1;
    end
endmodule
