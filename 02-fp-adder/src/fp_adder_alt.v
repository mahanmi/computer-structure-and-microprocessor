`default_nettype none

module fp_adder (
    input  wire [31:0] a,
    input  wire [31:0] b,
    output wire [31:0] s
);

  // level 0
  // unpack exponent and fraction

  wire sign_a = a[31];
  wire sign_b = b[31];

  wire [7:0] exp_a = a[30:23];
  wire [7:0] exp_b = b[30:23];

  wire [22:0] frac_a = a[22:0];
  wire [22:0] frac_b = b[22:0];

  // level 1
  // exponent is zero check

  wire [25:0] frac_mux_a = (exp_a == 0) ? {1'b0, frac_a, 2'b00} : {1'b1, frac_a, 2'b00};
  wire [25:0] frac_mux_b = (exp_b == 0) ? {1'b0, frac_b, 2'b00} : {1'b1, frac_b, 2'b00};

  wire [7:0] exp_mux_a = (exp_a == 0) ? 8'b00000001 : exp_a;
  wire [7:0] exp_mux_b = (exp_b == 0) ? 8'b00000001 : exp_b;

  // level 2
  // compare exponent

  wire borrow = (exp_mux_a < exp_mux_b) ? 1'b1 : 1'b0;  // borrow = 1 if exp_a < exp_b then shift frac_a to the right
  wire [7:0] exp_diff = (borrow) ? (exp_mux_b - exp_mux_a) : (exp_mux_a - exp_mux_b);  // calculate the difference in exponents
  wire [7:0] bigger_exp = (borrow) ? exp_mux_b : exp_mux_a;  // get the bigger exponent

  // level 2.5
  //calculate Sticky bit
  wire [25:0] opposite_shift = (borrow) ? frac_mux_a << (26 - exp_diff) : frac_mux_b << (26 - exp_diff);

  wire sticky = (opposite_shift == 0) ? 1'b0 : 1'b1;

  wire [26:0] frac_a_aligned = borrow ? {(frac_mux_a >> exp_diff), sticky} : {frac_mux_a, 1'b0};
  wire [26:0] frac_b_aligned = borrow ? {frac_mux_b, 1'b0} : {(frac_mux_b >> exp_diff), sticky};

  // level 3 Adder

  wire [28:0] frac_a_extended = {2'b00, frac_a_aligned};
  wire [28:0] frac_b_extended = {2'b00, frac_b_aligned};

  // level 3.5
  // sign-magnitude to 2's complement

  wire [28:0] frac_a_tc = (sign_a) ? ~frac_a_extended + 1 : frac_a_extended;
  wire [28:0] frac_b_tc = (sign_b) ? ~frac_b_extended + 1 : frac_b_extended;

  wire [28:0] sum_frac = frac_a_tc + frac_b_tc;

  // level 4
  // 2's complement to sign-magnitude

  wire frac_sign = sum_frac[28];
  wire [27:0] frac = (frac_sign) ? ~sum_frac[27:0] + 1 : sum_frac[27:0];

  // level 5
  // normalize
  wire [7:0] shift_to_normalize = frac[27]?0:frac[26]?1:frac[25]?2:frac[24]?3:frac[23]?4:frac[22]?5:frac[21]?6:frac[20]?7:frac[19]?8:frac[18]?9:frac[17]?10:frac[16]?11:frac[15]?12:frac[14]?13:frac[13]?14:frac[12]?15:frac[11]?16:frac[10]?17:frac[9]?18:frac[8]?19:frac[7]?20:frac[6]?21:frac[5]?22:frac[4]?23:frac[3]?24:frac[2]?25:frac[1]?26:frac[0]?27:28;

  wire [7:0] possible_shift=(bigger_exp>=shift_to_normalize)?shift_to_normalize:bigger_exp+1;

  wire [7:0] exponent = bigger_exp + 1 - possible_shift;

  wire [27:0] frac_normalized = (bigger_exp > shift_to_normalize) ? frac << shift_to_normalize : frac << bigger_exp;

  // level 6
  // round to even
  // calculate GSR

  wire g_bit, s_bit, r_bit;
  assign g_bit = frac_normalized[3];
  assign s_bit = frac_normalized[2];
  assign r_bit = (frac_normalized[1:0] == 0) ? 1'b0 : 1'b1;

  wire [24:0] rounded_frac = (g_bit & (s_bit | r_bit)) ? {1'b0, frac_normalized[27:4]} + 1 : (g_bit & frac_normalized[4]) ? {1'b0, frac_normalized[27:4]} + 1 : {1'b0, frac_normalized[27:4]};
  wire [22:0] final_frac = rounded_frac[24] ? rounded_frac[23:1] : rounded_frac[22:0];
  wire [7:0] final_exp = ((final_frac == 0) && (exp_diff == 0) && (shift_to_normalize == 28)) ? 0 : exponent + rounded_frac[24];
  // level 7
  // pack
  wire [31:0] packed_s = {frac_sign, final_exp, final_frac};

  assign s = packed_s;

endmodule

