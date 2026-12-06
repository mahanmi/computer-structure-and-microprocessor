module fp_adder (
    input  [31:0] a,
    input  [31:0] b,
    output [31:0] s
);
  wire [7:0] e_a = (a[30:23]) ? a[30:23] : 8'b00000001;
  wire [7:0] e_b = (b[30:23]) ? b[30:23] : 8'b00000001;
  wire [22:0] f_a = a[22:0];
  wire [22:0] f_b = b[22:0];
  wire s_a = a[31];
  wire s_b = b[31];

  wire hide_bit_a;
  wire hide_bit_b;

  assign hide_bit_a = (a[30:23] == 0) ? (0) : (1);
  assign hide_bit_b = (b[30:23] == 0) ? (0) : (1);

  wire [25:0] f_a_x = {hide_bit_a, f_a, 2'b00};
  wire [25:0] f_b_x = {hide_bit_b, f_b, 2'b00};

  wire ea_big_eb = (e_a > e_b) ? (1) : (0);
  wire [7:0] e_menha = (ea_big_eb) ? (e_a - e_b) : (e_b - e_a);
  wire [7:0] e_a_sh = (ea_big_eb) ? (e_a) : (e_a + e_menha);


  wire [25:0] f_a_x_sh = ea_big_eb ? (f_a_x) : (f_a_x >> e_menha);
  wire [25:0] f_b_x_sh = ea_big_eb ? (f_b_x >> e_menha) : (f_b_x);


  wire [25:0] f_a_x_d = ea_big_eb ? (0) : (f_a_x << (26 - e_menha));
  wire [25:0] f_b_x_d = ea_big_eb ? (f_b_x << (26 - e_menha)) : (0);

  wire f_a_S = (|f_a_x_d) ? (1) : 0;
  wire f_b_S = (|f_b_x_d) ? (1) : 0;

  wire [27:0] f_a_x_d_x = ({1'b0, f_a_x_sh, f_a_S});
  wire [27:0] f_b_x_d_x = ({1'b0, f_b_x_sh, f_b_S});

  wire [27:0] f_a_x_d_x_toc = s_a ? ((~{f_a_x_d_x}) + 1) : f_a_x_d_x;
  wire [27:0] f_b_x_d_x_toc = s_b ? ((~{f_b_x_d_x}) + 1) : f_b_x_d_x;

  wire [28:0] f_a_x_d_x_toc_x = {f_a_x_d_x_toc[27], f_a_x_d_x_toc};
  wire [28:0] f_b_x_d_x_toc_x = {f_b_x_d_x_toc[27], f_b_x_d_x_toc};


  wire [28:0] f_adder_toc = f_a_x_d_x_toc_x + f_b_x_d_x_toc_x;

  wire new_sign = f_adder_toc[28];
  wire [28:0] f_adder_toc_t = (~f_adder_toc + 1);
  wire [27:0] f_adder_sign = new_sign ? (f_adder_toc_t[27:0]) : (f_adder_toc[27:0]);

  wire [4:0]shift_e_2 = (f_adder_sign[27]==1) ? 0 :
                    (f_adder_sign[26]==1) ? 1:
                    (f_adder_sign[25]==1) ? 2:
                    (f_adder_sign[24]==1) ? 3:
                    (f_adder_sign[23]==1) ? 4:
                    (f_adder_sign[22]==1) ? 5:
                    (f_adder_sign[21]==1) ? 6:
                    (f_adder_sign[20]==1) ? 7:
                    (f_adder_sign[19]==1) ? 8:
                    (f_adder_sign[18]==1) ? 9:
                    (f_adder_sign[17]==1) ? 10:
                    (f_adder_sign[16]==1) ? 11:
                    (f_adder_sign[15]==1) ? 12:
                    (f_adder_sign[14]==1) ? 13:
                    (f_adder_sign[13]==1) ? 14:
                    (f_adder_sign[12]==1) ? 15:
                    (f_adder_sign[11]==1) ? 16:
                    (f_adder_sign[10]==1) ? 17:
                    (f_adder_sign[9]==1) ? 18:
                    (f_adder_sign[8]==1) ? 19:
                    (f_adder_sign[7]==1) ? 20:
                    (f_adder_sign[6]==1) ? 21:
                    (f_adder_sign[5]==1) ? 22:
                    (f_adder_sign[4]==1) ? 23:
                    (f_adder_sign[3]==1) ? 24:
                    (f_adder_sign[2]==1) ? 25:
                    (f_adder_sign[1]==1) ? 26:
                    (f_adder_sign[0]==1) ? 27:
                     28;
  wire [27:0]f_adder_sign_sh = (e_a_sh>=shift_e_2) ? f_adder_sign << shift_e_2 : f_adder_sign << e_a_sh;

  wire [7:0] ps = (e_a_sh >= shift_e_2) ? shift_e_2 : e_a_sh + 1;

  wire [7:0] e_a_sh_sh = e_a_sh + 1 - ps;


  wire bit_round = (f_adder_sign_sh[3]==0) ? (0) : 
                 (f_adder_sign_sh[2:0] > 0) ? (1) :
                 (f_adder_sign_sh[4]==1) ? (1) :
                 (0);

  wire [23:0] f_adder_sign_sh_s = f_adder_sign_sh[27:4];
  wire [24:0] f_adder_sign_sh_s_r = ({1'b0, f_adder_sign_sh_s} + bit_round);



  wire [23:0]f_adder_sign_sh_s_r_sh = (f_adder_sign_sh_s_r[24]==1) ? (f_adder_sign_sh_s_r[24:1]) : f_adder_sign_sh_s_r[23:0];
  wire [7:0] e_a_sh_sh_sh = e_a_sh_sh + f_adder_sign_sh_s_r[24];


  wire [22:0] f_fainal = f_adder_sign_sh_s_r_sh[22:0];
  wire [7:0] e_final = (f_adder_sign_sh_s_r == 0 & e_menha == 0) ? 0 : e_a_sh_sh_sh;
  wire s_fainal = (f_adder_sign_sh_s_r == 0 & e_menha == 0) ? 0 : new_sign;

  assign s = {s_fainal, e_final, f_fainal};
endmodule
