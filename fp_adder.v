`default_nettype none

module fp_adder (
    input wire [31:0]  a,
    input wire [31:0]  b,
    output wire [31:0] s
);
    wire [22:0] frac_a;
    wire [22:0] frac_b;
    wire [7:0] exp_a;
    wire [7:0] exp_b;
    wire [7:0] real_exp_a;
    wire [7:0] real_exp_b;
    wire [7:0] exp_sum;
    wire sign_a;
    wire sign_b;
    wire hidden_a;
    wire hidden_b;
    wire [25:0] fraction_A;
    wire [25:0] fraction_B;
    wire [8:0] diff;
    wire [8:0] neg_diff;
    wire [8:0] abs_diff;
    wire borrow;
    wire [25:0] shifted_right_small;
    wire [25:0] smaller_num;
    wire [25:0] bigger_num;
    wire S_bit;
    wire [26:0] BigAdder_smaller;
    wire [26:0] BigAdder_bigger;
    wire [27:0] smaller_2c;
    wire [27:0] bigger_2c;
    wire sign_smaller;
    wire sign_bigger;
    wire [27:0] sum_2c;
    ///////////////////////
    wire sum_sign;  /////////S
    wire [27:0] sum_mag;
    wire [26:0] sum_frac;
    wire [25:0] temp_bits;
    wire [4:0] shift_left;
    wire [4:0] final_shift_left;
    wire [26:0] norm_sum;
    wire [24:0] round_sum;
    wire [23:0] final_round;
    ///////////////////////
    wire [22:0] final_sum_farction;/////////F
    wire [7:0] final_exponent;//////////E
    wire [7:0] exp_sum2;
    wire [7:0] exp_sum3;
    

    assign frac_a = a[22:0];
    assign frac_b = b[22:0];

    assign exp_a = a[30:23];
    assign exp_b = b[30:23];

    assign sign_a = a[31];
    assign sign_b = b[31];

    assign hidden_a = exp_a[7] | exp_a[6] | exp_a[5] | exp_a[4] | exp_a[3] | exp_a[2] | exp_a[1] | exp_a[0];
    assign hidden_b = exp_b[7] | exp_b[6] | exp_b[5] | exp_b[4] | exp_b[3] | exp_b[2] | exp_b[1] | exp_b[0];

    assign fraction_A = {hidden_a, frac_a, 2'b00};
    assign fraction_B = {hidden_b, frac_b, 2'b00};

    assign real_exp_a = hidden_a ? exp_a : 1;
    assign real_exp_b = hidden_b ? exp_b : 1;

    assign diff = {1'b0, real_exp_a} - {1'b0, real_exp_b};
    assign borrow = diff[8]; // if 1 :A < B so shift A
    assign neg_diff = ~diff + 1;
    assign abs_diff = borrow ? neg_diff : diff;
    assign smaller_num = borrow ? fraction_A : fraction_B;
    assign bigger_num = borrow ? fraction_B : fraction_A;
    assign sign_smaller = borrow ? sign_a : sign_b;
    assign sign_bigger = borrow ? sign_b : sign_a;
    assign exp_sum = borrow ? real_exp_b : real_exp_a;

    assign shifted_right_small = borrow ? (fraction_A >> abs_diff) : (fraction_B >> abs_diff);
///////////////////////checkpoint////////////////////////Rounding smaller number/////////////////////
    assign temp_bits = (8'd26 - abs_diff) >= 1'b0 ? (smaller_num << (8'd26 - abs_diff)) : smaller_num; //if abs_diff > 26 ?????
    assign S_bit = |temp_bits;
    assign BigAdder_smaller = {shifted_right_small, S_bit};
    assign BigAdder_bigger = {bigger_num, 1'b0};

    assign smaller_2c = sign_smaller ? (~{1'b0, BigAdder_smaller} + 1) : {1'b0, BigAdder_smaller};
    assign bigger_2c = sign_bigger ? (~{1'b0, BigAdder_bigger} + 1) : {1'b0, BigAdder_bigger};
    assign sum_2c = bigger_2c + smaller_2c;////Overflow occurrs??????????fixed!!!

    assign sum_sign = (~smaller_2c[27] && ~bigger_2c[27] && sum_2c[27]) ? 1'b0 :
                        (smaller_2c[27] && bigger_2c[27] && ~sum_2c[27]) ? 1'b1 : sum_2c[27];
    assign sum_mag = sum_sign ? (~sum_2c + 1'b1) : sum_2c;

    assign sum_frac = sum_mag[27] ? {sum_mag[27:2], (sum_mag[1] | sum_mag[0])} : sum_mag[26:0] ;
    assign exp_sum3 = sum_mag[27] ? (exp_sum + 1'b1) : exp_sum;
    //sum_sign ? (~sum_2c + 1'b1) : sum_2c;

    assign shift_left = sum_frac[26] ? 0 :
                        sum_frac[25] ? 1 :
                        sum_frac[24] ? 2 :
                        sum_frac[23] ? 3 :
                        sum_frac[22] ? 4 :
                        sum_frac[21] ? 5 :
                        sum_frac[20] ? 6 :
                        sum_frac[19] ? 7 :
                        sum_frac[18] ? 8 :
                        sum_frac[17] ? 9 :
                        sum_frac[16] ? 10 :
                        sum_frac[15] ? 11 :
                        sum_frac[14] ? 12 :
                        sum_frac[13] ? 13 :
                        sum_frac[12] ? 14 :
                        sum_frac[11] ? 15 :
                        sum_frac[10] ? 16 :
                        sum_frac[9] ? 17 :
                        sum_frac[8] ? 18 :
                        sum_frac[7] ? 19 :
                        sum_frac[6] ? 20 :
                        sum_frac[5] ? 21 :
                        sum_frac[4] ? 22 :
                        sum_frac[3] ? 23 :
                        sum_frac[2] ? 24 :
                        sum_frac[1] ? 25 :
                        sum_frac[0] ? 26 : 0;
    
    assign exp_sum2 = (exp_sum3 > shift_left) ? (exp_sum3 - shift_left) : 1'b0 ; // if exp_sum < shift_left???
    assign norm_sum = (exp_sum3 > shift_left) ? (sum_frac << shift_left) : (sum_frac << exp_sum3 - 1'b1);//////FAQ mojtaba...
    assign round_sum = (norm_sum[2] == 0) ? {1'b0, norm_sum[26:3]} : 
                        (norm_sum[1] || norm_sum[0]) ? ({1'b0, norm_sum[26:3]} + 1'b1) :
                        norm_sum[3] ? ({1'b0, norm_sum[26:3]} + 1'b1) : {1'b0, norm_sum[26:3]};

    assign final_round = round_sum[24] ? (round_sum >> 1'b1) : round_sum;

    assign final_sum_farction = final_round[22:0];
    assign final_exponent = round_sum[24] ? (exp_sum2 + 1'b1) : exp_sum2;

//    assign s = {sum_sign, final_exponent, final_sum_farction};
    assign s = (norm_sum == 1'b0) ? 32'h00000000 : {sum_sign, final_exponent, final_sum_farction};
    
    


endmodule