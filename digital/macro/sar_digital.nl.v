module sar_digital (clk,
    cmp,
    cmp_clk,
    rst_n,
    sample,
    dac,
    ui_in,
    uio_oe,
    uio_out,
    uo_out);
 input clk;
 input cmp;
 output cmp_clk;
 input rst_n;
 output sample;
 output [7:0] dac;
 input [1:0] ui_in;
 output [7:0] uio_oe;
 output [7:0] uio_out;
 output [7:0] uo_out;

 wire _000_;
 wire _001_;
 wire _002_;
 wire _003_;
 wire _004_;
 wire _005_;
 wire _006_;
 wire _007_;
 wire _008_;
 wire _009_;
 wire _010_;
 wire _011_;
 wire _012_;
 wire _013_;
 wire _014_;
 wire _015_;
 wire _016_;
 wire _017_;
 wire _018_;
 wire _019_;
 wire _020_;
 wire _021_;
 wire _022_;
 wire _023_;
 wire _024_;
 wire _025_;
 wire _026_;
 wire _027_;
 wire _028_;
 wire _029_;
 wire _030_;
 wire _031_;
 wire _032_;
 wire _033_;
 wire _034_;
 wire _035_;
 wire _036_;
 wire _037_;
 wire _038_;
 wire _039_;
 wire _040_;
 wire _041_;
 wire _042_;
 wire _043_;
 wire _044_;
 wire _045_;
 wire _046_;
 wire _047_;
 wire _048_;
 wire _049_;
 wire _050_;
 wire _051_;
 wire _052_;
 wire _053_;
 wire _054_;
 wire _055_;
 wire _056_;
 wire _057_;
 wire _058_;
 wire _059_;
 wire _060_;
 wire _061_;
 wire _062_;
 wire _063_;
 wire _064_;
 wire _065_;
 wire _066_;
 wire _067_;
 wire _068_;
 wire _069_;
 wire _070_;
 wire _071_;
 wire _072_;
 wire _073_;
 wire _074_;
 wire _075_;
 wire _076_;
 wire _077_;
 wire _078_;
 wire _079_;
 wire _080_;
 wire _081_;
 wire busy;
 wire net1;
 wire net5;
 wire net6;
 wire net7;
 wire net8;
 wire net9;
 wire net10;
 wire net11;
 wire net12;
 wire net13;
 wire done;
 wire net2;
 wire net14;
 wire \u_sar.bit_idx[0] ;
 wire \u_sar.bit_idx[1] ;
 wire \u_sar.bit_idx[2] ;
 wire \u_sar.phase ;
 wire \u_sar.scount[0] ;
 wire \u_sar.scount[1] ;
 wire \u_sar.scount[2] ;
 wire \u_sar.scount[3] ;
 wire \u_sar.start_sync[0] ;
 wire \u_sar.start_sync[1] ;
 wire \u_sar.state[0] ;
 wire \u_sar.state[1] ;
 wire net3;
 wire net4;
 wire net71;
 wire clknet_0_clk;
 wire net59;
 wire net60;
 wire net61;
 wire net62;
 wire net63;
 wire net64;
 wire net15;
 wire net16;
 wire net65;
 wire net66;
 wire net67;
 wire net68;
 wire net69;
 wire net70;
 wire net17;
 wire net18;
 wire net19;
 wire net20;
 wire net21;
 wire net22;
 wire net23;
 wire net24;
 wire net32;
 wire net31;
 wire net30;
 wire net29;
 wire net28;
 wire net45;
 wire net44;
 wire net43;
 wire net42;
 wire net41;
 wire net25;
 wire net27;
 wire net40;
 wire net39;
 wire net38;
 wire net37;
 wire net36;
 wire net35;
 wire net34;
 wire net33;
 wire net26;
 wire net46;
 wire net47;
 wire net48;
 wire net49;
 wire net50;
 wire net51;
 wire net52;
 wire net53;
 wire net54;
 wire net55;
 wire net56;
 wire net57;
 wire net58;
 wire net;
 wire clknet_3_0__leaf_clk;
 wire clknet_3_1__leaf_clk;
 wire clknet_3_2__leaf_clk;
 wire clknet_3_3__leaf_clk;
 wire clknet_3_4__leaf_clk;
 wire clknet_3_5__leaf_clk;
 wire clknet_3_6__leaf_clk;
 wire clknet_3_7__leaf_clk;
 wire net72;
 wire net73;
 wire net74;
 wire net75;
 wire net76;
 wire net77;
 wire net78;
 wire net79;
 wire net80;
 wire net81;
 wire net82;
 wire net83;
 wire net84;
 wire net85;
 wire net86;
 wire net87;
 wire net88;
 wire net89;
 wire net90;
 wire net91;
 wire net92;
 wire net93;
 wire net94;
 wire net95;
 wire net96;
 wire net97;
 wire net98;
 wire net99;
 wire net100;
 wire net101;
 wire net102;

 sky130_fd_sc_hd__decap_3 FILLER_0_109 ();
 sky130_ef_sc_hd__decap_12 FILLER_0_113 ();
 sky130_ef_sc_hd__decap_12 FILLER_0_125 ();
 sky130_fd_sc_hd__decap_3 FILLER_0_137 ();
 sky130_fd_sc_hd__decap_8 FILLER_0_141 ();
 sky130_ef_sc_hd__decap_12 FILLER_0_15 ();
 sky130_fd_sc_hd__fill_1 FILLER_0_158 ();
 sky130_fd_sc_hd__decap_3 FILLER_0_169 ();
 sky130_fd_sc_hd__fill_2 FILLER_0_180 ();
 sky130_fd_sc_hd__fill_2 FILLER_0_188 ();
 sky130_fd_sc_hd__fill_2 FILLER_0_200 ();
 sky130_fd_sc_hd__fill_1 FILLER_0_211 ();
 sky130_fd_sc_hd__decap_3 FILLER_0_218 ();
 sky130_fd_sc_hd__fill_1 FILLER_0_231 ();
 sky130_fd_sc_hd__fill_1 FILLER_0_238 ();
 sky130_fd_sc_hd__fill_1 FILLER_0_248 ();
 sky130_ef_sc_hd__decap_12 FILLER_0_259 ();
 sky130_fd_sc_hd__fill_1 FILLER_0_27 ();
 sky130_fd_sc_hd__decap_8 FILLER_0_271 ();
 sky130_fd_sc_hd__fill_1 FILLER_0_279 ();
 sky130_ef_sc_hd__decap_12 FILLER_0_281 ();
 sky130_ef_sc_hd__decap_12 FILLER_0_29 ();
 sky130_fd_sc_hd__decap_6 FILLER_0_293 ();
 sky130_ef_sc_hd__decap_12 FILLER_0_3 ();
 sky130_ef_sc_hd__decap_12 FILLER_0_41 ();
 sky130_fd_sc_hd__decap_3 FILLER_0_53 ();
 sky130_ef_sc_hd__decap_12 FILLER_0_57 ();
 sky130_ef_sc_hd__decap_12 FILLER_0_69 ();
 sky130_fd_sc_hd__decap_3 FILLER_0_81 ();
 sky130_ef_sc_hd__decap_12 FILLER_0_85 ();
 sky130_ef_sc_hd__decap_12 FILLER_0_97 ();
 sky130_fd_sc_hd__decap_4 FILLER_10_116 ();
 sky130_fd_sc_hd__fill_1 FILLER_10_120 ();
 sky130_ef_sc_hd__decap_12 FILLER_10_15 ();
 sky130_fd_sc_hd__fill_2 FILLER_10_182 ();
 sky130_fd_sc_hd__fill_1 FILLER_10_225 ();
 sky130_fd_sc_hd__decap_3 FILLER_10_235 ();
 sky130_fd_sc_hd__decap_6 FILLER_10_246 ();
 sky130_fd_sc_hd__decap_4 FILLER_10_253 ();
 sky130_fd_sc_hd__fill_1 FILLER_10_257 ();
 sky130_fd_sc_hd__fill_1 FILLER_10_27 ();
 sky130_fd_sc_hd__decap_4 FILLER_10_287 ();
 sky130_ef_sc_hd__decap_12 FILLER_10_29 ();
 sky130_fd_sc_hd__fill_1 FILLER_10_291 ();
 sky130_fd_sc_hd__decap_4 FILLER_10_295 ();
 sky130_ef_sc_hd__decap_12 FILLER_10_3 ();
 sky130_fd_sc_hd__fill_1 FILLER_10_49 ();
 sky130_ef_sc_hd__decap_12 FILLER_10_58 ();
 sky130_ef_sc_hd__decap_12 FILLER_10_70 ();
 sky130_fd_sc_hd__fill_2 FILLER_10_82 ();
 sky130_fd_sc_hd__decap_6 FILLER_10_85 ();
 sky130_fd_sc_hd__fill_1 FILLER_10_91 ();
 sky130_fd_sc_hd__fill_2 FILLER_10_99 ();
 sky130_fd_sc_hd__fill_1 FILLER_11_113 ();
 sky130_fd_sc_hd__fill_1 FILLER_11_144 ();
 sky130_ef_sc_hd__decap_12 FILLER_11_15 ();
 sky130_fd_sc_hd__fill_1 FILLER_11_172 ();
 sky130_fd_sc_hd__fill_1 FILLER_11_181 ();
 sky130_fd_sc_hd__decap_8 FILLER_11_213 ();
 sky130_fd_sc_hd__decap_3 FILLER_11_221 ();
 sky130_fd_sc_hd__fill_2 FILLER_11_225 ();
 sky130_fd_sc_hd__decap_8 FILLER_11_235 ();
 sky130_fd_sc_hd__decap_3 FILLER_11_243 ();
 sky130_fd_sc_hd__decap_4 FILLER_11_253 ();
 sky130_fd_sc_hd__fill_1 FILLER_11_257 ();
 sky130_fd_sc_hd__fill_1 FILLER_11_27 ();
 sky130_fd_sc_hd__decap_6 FILLER_11_274 ();
 sky130_fd_sc_hd__decap_8 FILLER_11_29 ();
 sky130_fd_sc_hd__fill_2 FILLER_11_297 ();
 sky130_ef_sc_hd__decap_12 FILLER_11_3 ();
 sky130_fd_sc_hd__fill_1 FILLER_11_37 ();
 sky130_fd_sc_hd__decap_3 FILLER_11_41 ();
 sky130_fd_sc_hd__decap_3 FILLER_11_47 ();
 sky130_fd_sc_hd__decap_3 FILLER_11_53 ();
 sky130_fd_sc_hd__fill_2 FILLER_11_60 ();
 sky130_fd_sc_hd__decap_3 FILLER_11_65 ();
 sky130_fd_sc_hd__decap_3 FILLER_11_71 ();
 sky130_fd_sc_hd__decap_3 FILLER_11_77 ();
 sky130_fd_sc_hd__fill_1 FILLER_11_83 ();
 sky130_fd_sc_hd__decap_6 FILLER_1_113 ();
 sky130_fd_sc_hd__fill_1 FILLER_1_119 ();
 sky130_fd_sc_hd__decap_4 FILLER_1_125 ();
 sky130_fd_sc_hd__fill_1 FILLER_1_129 ();
 sky130_ef_sc_hd__decap_12 FILLER_1_15 ();
 sky130_ef_sc_hd__decap_12 FILLER_1_151 ();
 sky130_fd_sc_hd__decap_4 FILLER_1_163 ();
 sky130_fd_sc_hd__fill_1 FILLER_1_167 ();
 sky130_fd_sc_hd__decap_8 FILLER_1_169 ();
 sky130_fd_sc_hd__fill_2 FILLER_1_177 ();
 sky130_fd_sc_hd__decap_8 FILLER_1_203 ();
 sky130_fd_sc_hd__fill_1 FILLER_1_211 ();
 sky130_fd_sc_hd__fill_2 FILLER_1_225 ();
 sky130_fd_sc_hd__fill_2 FILLER_1_238 ();
 sky130_ef_sc_hd__decap_12 FILLER_1_261 ();
 sky130_ef_sc_hd__decap_12 FILLER_1_27 ();
 sky130_fd_sc_hd__decap_6 FILLER_1_273 ();
 sky130_fd_sc_hd__fill_1 FILLER_1_279 ();
 sky130_ef_sc_hd__decap_12 FILLER_1_281 ();
 sky130_fd_sc_hd__decap_6 FILLER_1_293 ();
 sky130_ef_sc_hd__decap_12 FILLER_1_3 ();
 sky130_fd_sc_hd__fill_2 FILLER_1_39 ();
 sky130_fd_sc_hd__decap_6 FILLER_1_50 ();
 sky130_fd_sc_hd__decap_4 FILLER_1_65 ();
 sky130_fd_sc_hd__fill_1 FILLER_1_69 ();
 sky130_fd_sc_hd__decap_4 FILLER_2_126 ();
 sky130_fd_sc_hd__fill_1 FILLER_2_130 ();
 sky130_fd_sc_hd__fill_2 FILLER_2_141 ();
 sky130_ef_sc_hd__decap_12 FILLER_2_15 ();
 sky130_fd_sc_hd__decap_3 FILLER_2_185 ();
 sky130_fd_sc_hd__decap_4 FILLER_2_212 ();
 sky130_fd_sc_hd__decap_3 FILLER_2_237 ();
 sky130_fd_sc_hd__decap_4 FILLER_2_248 ();
 sky130_fd_sc_hd__decap_6 FILLER_2_253 ();
 sky130_fd_sc_hd__fill_1 FILLER_2_27 ();
 sky130_ef_sc_hd__decap_12 FILLER_2_280 ();
 sky130_ef_sc_hd__decap_12 FILLER_2_29 ();
 sky130_fd_sc_hd__decap_6 FILLER_2_292 ();
 sky130_fd_sc_hd__fill_1 FILLER_2_298 ();
 sky130_ef_sc_hd__decap_12 FILLER_2_3 ();
 sky130_fd_sc_hd__decap_3 FILLER_2_41 ();
 sky130_fd_sc_hd__decap_4 FILLER_2_71 ();
 sky130_fd_sc_hd__decap_4 FILLER_2_85 ();
 sky130_fd_sc_hd__decap_4 FILLER_3_113 ();
 sky130_fd_sc_hd__decap_6 FILLER_3_137 ();
 sky130_fd_sc_hd__fill_1 FILLER_3_143 ();
 sky130_ef_sc_hd__decap_12 FILLER_3_15 ();
 sky130_fd_sc_hd__decap_4 FILLER_3_156 ();
 sky130_fd_sc_hd__fill_1 FILLER_3_160 ();
 sky130_fd_sc_hd__decap_4 FILLER_3_164 ();
 sky130_fd_sc_hd__fill_1 FILLER_3_176 ();
 sky130_fd_sc_hd__decap_4 FILLER_3_185 ();
 sky130_fd_sc_hd__fill_1 FILLER_3_189 ();
 sky130_fd_sc_hd__fill_2 FILLER_3_206 ();
 sky130_fd_sc_hd__decap_3 FILLER_3_213 ();
 sky130_fd_sc_hd__decap_8 FILLER_3_27 ();
 sky130_fd_sc_hd__fill_1 FILLER_3_279 ();
 sky130_ef_sc_hd__decap_12 FILLER_3_281 ();
 sky130_fd_sc_hd__decap_6 FILLER_3_293 ();
 sky130_ef_sc_hd__decap_12 FILLER_3_3 ();
 sky130_fd_sc_hd__decap_4 FILLER_3_57 ();
 sky130_fd_sc_hd__fill_1 FILLER_3_61 ();
 sky130_fd_sc_hd__decap_3 FILLER_3_82 ();
 sky130_fd_sc_hd__fill_2 FILLER_3_93 ();
 sky130_fd_sc_hd__decap_4 FILLER_4_104 ();
 sky130_fd_sc_hd__decap_4 FILLER_4_127 ();
 sky130_fd_sc_hd__decap_3 FILLER_4_137 ();
 sky130_fd_sc_hd__fill_1 FILLER_4_148 ();
 sky130_ef_sc_hd__decap_12 FILLER_4_15 ();
 sky130_fd_sc_hd__decap_3 FILLER_4_164 ();
 sky130_fd_sc_hd__fill_1 FILLER_4_179 ();
 sky130_fd_sc_hd__decap_4 FILLER_4_192 ();
 sky130_fd_sc_hd__fill_2 FILLER_4_197 ();
 sky130_fd_sc_hd__decap_8 FILLER_4_204 ();
 sky130_fd_sc_hd__fill_1 FILLER_4_215 ();
 sky130_fd_sc_hd__decap_6 FILLER_4_245 ();
 sky130_fd_sc_hd__fill_1 FILLER_4_251 ();
 sky130_fd_sc_hd__decap_4 FILLER_4_253 ();
 sky130_fd_sc_hd__fill_1 FILLER_4_257 ();
 sky130_fd_sc_hd__fill_1 FILLER_4_27 ();
 sky130_ef_sc_hd__decap_12 FILLER_4_278 ();
 sky130_fd_sc_hd__decap_6 FILLER_4_29 ();
 sky130_fd_sc_hd__decap_8 FILLER_4_290 ();
 sky130_fd_sc_hd__fill_1 FILLER_4_298 ();
 sky130_ef_sc_hd__decap_12 FILLER_4_3 ();
 sky130_fd_sc_hd__decap_3 FILLER_4_66 ();
 sky130_fd_sc_hd__decap_8 FILLER_4_74 ();
 sky130_fd_sc_hd__fill_2 FILLER_4_82 ();
 sky130_ef_sc_hd__decap_12 FILLER_4_92 ();
 sky130_fd_sc_hd__decap_8 FILLER_5_104 ();
 sky130_fd_sc_hd__decap_6 FILLER_5_113 ();
 sky130_fd_sc_hd__decap_6 FILLER_5_128 ();
 sky130_fd_sc_hd__fill_1 FILLER_5_139 ();
 sky130_fd_sc_hd__decap_6 FILLER_5_145 ();
 sky130_ef_sc_hd__decap_12 FILLER_5_15 ();
 sky130_fd_sc_hd__decap_6 FILLER_5_161 ();
 sky130_fd_sc_hd__fill_1 FILLER_5_167 ();
 sky130_fd_sc_hd__decap_3 FILLER_5_176 ();
 sky130_ef_sc_hd__decap_12 FILLER_5_188 ();
 sky130_fd_sc_hd__decap_8 FILLER_5_200 ();
 sky130_fd_sc_hd__fill_1 FILLER_5_208 ();
 sky130_ef_sc_hd__decap_12 FILLER_5_235 ();
 sky130_fd_sc_hd__decap_4 FILLER_5_247 ();
 sky130_fd_sc_hd__fill_1 FILLER_5_251 ();
 sky130_ef_sc_hd__decap_12 FILLER_5_27 ();
 sky130_fd_sc_hd__decap_4 FILLER_5_275 ();
 sky130_fd_sc_hd__fill_1 FILLER_5_279 ();
 sky130_fd_sc_hd__decap_4 FILLER_5_281 ();
 sky130_fd_sc_hd__decap_6 FILLER_5_292 ();
 sky130_fd_sc_hd__fill_1 FILLER_5_298 ();
 sky130_ef_sc_hd__decap_12 FILLER_5_3 ();
 sky130_fd_sc_hd__fill_1 FILLER_5_39 ();
 sky130_ef_sc_hd__decap_12 FILLER_5_62 ();
 sky130_fd_sc_hd__decap_8 FILLER_5_74 ();
 sky130_ef_sc_hd__decap_12 FILLER_5_92 ();
 sky130_fd_sc_hd__fill_1 FILLER_6_103 ();
 sky130_ef_sc_hd__decap_12 FILLER_6_116 ();
 sky130_ef_sc_hd__decap_12 FILLER_6_128 ();
 sky130_ef_sc_hd__decap_12 FILLER_6_141 ();
 sky130_ef_sc_hd__decap_12 FILLER_6_15 ();
 sky130_fd_sc_hd__decap_4 FILLER_6_153 ();
 sky130_ef_sc_hd__decap_12 FILLER_6_177 ();
 sky130_fd_sc_hd__decap_6 FILLER_6_189 ();
 sky130_fd_sc_hd__fill_1 FILLER_6_195 ();
 sky130_ef_sc_hd__decap_12 FILLER_6_239 ();
 sky130_fd_sc_hd__fill_1 FILLER_6_251 ();
 sky130_fd_sc_hd__fill_1 FILLER_6_253 ();
 sky130_fd_sc_hd__fill_1 FILLER_6_27 ();
 sky130_fd_sc_hd__decap_4 FILLER_6_274 ();
 sky130_fd_sc_hd__decap_8 FILLER_6_29 ();
 sky130_ef_sc_hd__decap_12 FILLER_6_3 ();
 sky130_fd_sc_hd__fill_2 FILLER_6_37 ();
 sky130_fd_sc_hd__decap_8 FILLER_6_69 ();
 sky130_fd_sc_hd__fill_1 FILLER_6_83 ();
 sky130_fd_sc_hd__decap_8 FILLER_6_95 ();
 sky130_fd_sc_hd__decap_4 FILLER_7_107 ();
 sky130_fd_sc_hd__fill_1 FILLER_7_111 ();
 sky130_fd_sc_hd__decap_6 FILLER_7_113 ();
 sky130_fd_sc_hd__fill_1 FILLER_7_124 ();
 sky130_fd_sc_hd__fill_2 FILLER_7_129 ();
 sky130_fd_sc_hd__decap_8 FILLER_7_137 ();
 sky130_fd_sc_hd__decap_3 FILLER_7_145 ();
 sky130_ef_sc_hd__decap_12 FILLER_7_15 ();
 sky130_fd_sc_hd__decap_4 FILLER_7_163 ();
 sky130_fd_sc_hd__fill_1 FILLER_7_167 ();
 sky130_fd_sc_hd__fill_1 FILLER_7_169 ();
 sky130_fd_sc_hd__decap_8 FILLER_7_173 ();
 sky130_fd_sc_hd__fill_2 FILLER_7_181 ();
 sky130_fd_sc_hd__decap_4 FILLER_7_220 ();
 sky130_fd_sc_hd__fill_1 FILLER_7_225 ();
 sky130_ef_sc_hd__decap_12 FILLER_7_234 ();
 sky130_fd_sc_hd__fill_1 FILLER_7_246 ();
 sky130_fd_sc_hd__decap_3 FILLER_7_255 ();
 sky130_fd_sc_hd__decap_8 FILLER_7_27 ();
 sky130_fd_sc_hd__fill_2 FILLER_7_278 ();
 sky130_fd_sc_hd__fill_2 FILLER_7_297 ();
 sky130_ef_sc_hd__decap_12 FILLER_7_3 ();
 sky130_fd_sc_hd__fill_2 FILLER_7_35 ();
 sky130_fd_sc_hd__fill_1 FILLER_7_57 ();
 sky130_fd_sc_hd__decap_3 FILLER_7_65 ();
 sky130_fd_sc_hd__decap_4 FILLER_7_75 ();
 sky130_fd_sc_hd__fill_1 FILLER_7_79 ();
 sky130_ef_sc_hd__decap_12 FILLER_8_107 ();
 sky130_fd_sc_hd__fill_1 FILLER_8_119 ();
 sky130_fd_sc_hd__fill_1 FILLER_8_136 ();
 sky130_ef_sc_hd__decap_12 FILLER_8_15 ();
 sky130_fd_sc_hd__fill_1 FILLER_8_174 ();
 sky130_fd_sc_hd__decap_4 FILLER_8_197 ();
 sky130_fd_sc_hd__fill_1 FILLER_8_201 ();
 sky130_fd_sc_hd__fill_2 FILLER_8_211 ();
 sky130_fd_sc_hd__decap_8 FILLER_8_234 ();
 sky130_fd_sc_hd__fill_1 FILLER_8_242 ();
 sky130_fd_sc_hd__decap_4 FILLER_8_253 ();
 sky130_fd_sc_hd__fill_1 FILLER_8_27 ();
 sky130_fd_sc_hd__decap_6 FILLER_8_29 ();
 sky130_ef_sc_hd__decap_12 FILLER_8_3 ();
 sky130_fd_sc_hd__fill_1 FILLER_8_35 ();
 sky130_ef_sc_hd__decap_12 FILLER_8_65 ();
 sky130_fd_sc_hd__fill_1 FILLER_8_77 ();
 sky130_fd_sc_hd__fill_2 FILLER_8_85 ();
 sky130_fd_sc_hd__decap_3 FILLER_9_109 ();
 sky130_fd_sc_hd__fill_2 FILLER_9_134 ();
 sky130_ef_sc_hd__decap_12 FILLER_9_15 ();
 sky130_fd_sc_hd__fill_2 FILLER_9_157 ();
 sky130_fd_sc_hd__fill_1 FILLER_9_167 ();
 sky130_fd_sc_hd__decap_6 FILLER_9_190 ();
 sky130_fd_sc_hd__decap_3 FILLER_9_217 ();
 sky130_fd_sc_hd__decap_8 FILLER_9_27 ();
 sky130_fd_sc_hd__decap_4 FILLER_9_276 ();
 sky130_fd_sc_hd__decap_4 FILLER_9_281 ();
 sky130_fd_sc_hd__fill_1 FILLER_9_285 ();
 sky130_fd_sc_hd__decap_4 FILLER_9_294 ();
 sky130_fd_sc_hd__fill_1 FILLER_9_298 ();
 sky130_ef_sc_hd__decap_12 FILLER_9_3 ();
 sky130_ef_sc_hd__decap_12 FILLER_9_57 ();
 sky130_ef_sc_hd__decap_12 FILLER_9_69 ();
 sky130_fd_sc_hd__decap_6 FILLER_9_81 ();
 sky130_fd_sc_hd__fill_1 FILLER_9_87 ();
 sky130_fd_sc_hd__decap_3 PHY_EDGE_ROW_0_Left_12 ();
 sky130_fd_sc_hd__decap_3 PHY_EDGE_ROW_0_Right_0 ();
 sky130_fd_sc_hd__decap_3 PHY_EDGE_ROW_10_Left_22 ();
 sky130_fd_sc_hd__decap_3 PHY_EDGE_ROW_10_Right_10 ();
 sky130_fd_sc_hd__decap_3 PHY_EDGE_ROW_11_Left_23 ();
 sky130_fd_sc_hd__decap_3 PHY_EDGE_ROW_11_Right_11 ();
 sky130_fd_sc_hd__decap_3 PHY_EDGE_ROW_1_Left_13 ();
 sky130_fd_sc_hd__decap_3 PHY_EDGE_ROW_1_Right_1 ();
 sky130_fd_sc_hd__decap_3 PHY_EDGE_ROW_2_Left_14 ();
 sky130_fd_sc_hd__decap_3 PHY_EDGE_ROW_2_Right_2 ();
 sky130_fd_sc_hd__decap_3 PHY_EDGE_ROW_3_Left_15 ();
 sky130_fd_sc_hd__decap_3 PHY_EDGE_ROW_3_Right_3 ();
 sky130_fd_sc_hd__decap_3 PHY_EDGE_ROW_4_Left_16 ();
 sky130_fd_sc_hd__decap_3 PHY_EDGE_ROW_4_Right_4 ();
 sky130_fd_sc_hd__decap_3 PHY_EDGE_ROW_5_Left_17 ();
 sky130_fd_sc_hd__decap_3 PHY_EDGE_ROW_5_Right_5 ();
 sky130_fd_sc_hd__decap_3 PHY_EDGE_ROW_6_Left_18 ();
 sky130_fd_sc_hd__decap_3 PHY_EDGE_ROW_6_Right_6 ();
 sky130_fd_sc_hd__decap_3 PHY_EDGE_ROW_7_Left_19 ();
 sky130_fd_sc_hd__decap_3 PHY_EDGE_ROW_7_Right_7 ();
 sky130_fd_sc_hd__decap_3 PHY_EDGE_ROW_8_Left_20 ();
 sky130_fd_sc_hd__decap_3 PHY_EDGE_ROW_8_Right_8 ();
 sky130_fd_sc_hd__decap_3 PHY_EDGE_ROW_9_Left_21 ();
 sky130_fd_sc_hd__decap_3 PHY_EDGE_ROW_9_Right_9 ();
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_0_24 ();
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_0_25 ();
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_0_26 ();
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_0_27 ();
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_0_28 ();
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_0_29 ();
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_0_30 ();
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_0_31 ();
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_0_32 ();
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_0_33 ();
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_10_79 ();
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_10_80 ();
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_10_81 ();
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_10_82 ();
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_10_83 ();
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_11_84 ();
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_11_85 ();
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_11_86 ();
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_11_87 ();
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_11_88 ();
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_11_89 ();
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_11_90 ();
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_11_91 ();
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_11_92 ();
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_11_93 ();
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_1_34 ();
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_1_35 ();
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_1_36 ();
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_1_37 ();
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_1_38 ();
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_2_39 ();
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_2_40 ();
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_2_41 ();
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_2_42 ();
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_2_43 ();
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_3_44 ();
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_3_45 ();
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_3_46 ();
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_3_47 ();
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_3_48 ();
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_4_49 ();
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_4_50 ();
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_4_51 ();
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_4_52 ();
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_4_53 ();
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_5_54 ();
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_5_55 ();
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_5_56 ();
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_5_57 ();
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_5_58 ();
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_6_59 ();
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_6_60 ();
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_6_61 ();
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_6_62 ();
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_6_63 ();
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_7_64 ();
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_7_65 ();
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_7_66 ();
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_7_67 ();
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_7_68 ();
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_8_69 ();
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_8_70 ();
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_8_71 ();
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_8_72 ();
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_8_73 ();
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_9_74 ();
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_9_75 ();
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_9_76 ();
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_9_77 ();
 sky130_fd_sc_hd__tapvpwrvgnd_1 TAP_TAPCELL_ROW_9_78 ();
 sky130_fd_sc_hd__inv_2 _082_ (.A(net46),
    .Y(_052_));
 sky130_fd_sc_hd__inv_2 _083_ (.A(net102),
    .Y(_053_));
 sky130_fd_sc_hd__nor2_2 _084_ (.A(net102),
    .B(net47),
    .Y(_054_));
 sky130_fd_sc_hd__nor3_2 _085_ (.A(net46),
    .B(net102),
    .C(net47),
    .Y(_055_));
 sky130_fd_sc_hd__nand2b_2 _086_ (.A_N(net51),
    .B(net50),
    .Y(_056_));
 sky130_fd_sc_hd__and4b_2 _087_ (.A_N(net51),
    .B(_055_),
    .C(\u_sar.phase ),
    .D(net50),
    .X(_000_));
 sky130_fd_sc_hd__or2_2 _088_ (.A(net50),
    .B(net51),
    .X(busy));
 sky130_fd_sc_hd__or2_2 _089_ (.A(\u_sar.scount[0] ),
    .B(\u_sar.scount[1] ),
    .X(_057_));
 sky130_fd_sc_hd__nor2_2 _090_ (.A(\u_sar.scount[2] ),
    .B(_057_),
    .Y(_058_));
 sky130_fd_sc_hd__or4_2 _091_ (.A(\u_sar.scount[0] ),
    .B(\u_sar.scount[1] ),
    .C(\u_sar.scount[3] ),
    .D(\u_sar.scount[2] ),
    .X(_059_));
 sky130_fd_sc_hd__and2b_2 _092_ (.A_N(net50),
    .B(net51),
    .X(_060_));
 sky130_fd_sc_hd__nand2b_2 _093_ (.A_N(net50),
    .B(net51),
    .Y(_061_));
 sky130_fd_sc_hd__nand2_2 _094_ (.A(_059_),
    .B(_060_),
    .Y(_062_));
 sky130_fd_sc_hd__nor3b_2 _095_ (.A(\u_sar.phase ),
    .B(net51),
    .C_N(net50),
    .Y(_063_));
 sky130_fd_sc_hd__or2_2 _096_ (.A(\u_sar.phase ),
    .B(_056_),
    .X(_064_));
 sky130_fd_sc_hd__a21oi_2 _097_ (.A1(_059_),
    .A2(_060_),
    .B1(_063_),
    .Y(_065_));
 sky130_fd_sc_hd__nor2_2 _098_ (.A(net4),
    .B(_056_),
    .Y(_066_));
 sky130_fd_sc_hd__and2_2 _099_ (.A(net50),
    .B(net51),
    .X(_067_));
 sky130_fd_sc_hd__nor2_2 _100_ (.A(_055_),
    .B(_056_),
    .Y(_068_));
 sky130_fd_sc_hd__a211oi_2 _101_ (.A1(_059_),
    .A2(_060_),
    .B1(_063_),
    .C1(_067_),
    .Y(_069_));
 sky130_fd_sc_hd__or3b_2 _102_ (.A(_066_),
    .B(_068_),
    .C_N(_069_),
    .X(_070_));
 sky130_fd_sc_hd__and2b_2 _103_ (.A_N(\u_sar.start_sync[1] ),
    .B(\u_sar.start_sync[0] ),
    .X(_071_));
 sky130_fd_sc_hd__nor3_2 _104_ (.A(net4),
    .B(busy),
    .C(_071_),
    .Y(_072_));
 sky130_fd_sc_hd__or3_2 _105_ (.A(net4),
    .B(busy),
    .C(_071_),
    .X(_073_));
 sky130_fd_sc_hd__or3b_2 _106_ (.A(_068_),
    .B(_072_),
    .C_N(_065_),
    .X(_074_));
 sky130_fd_sc_hd__o41a_2 _107_ (.A1(\u_sar.state[0] ),
    .A2(_063_),
    .A3(_068_),
    .A4(_072_),
    .B1(_062_),
    .X(_075_));
 sky130_fd_sc_hd__nor2_2 _108_ (.A(_066_),
    .B(_075_),
    .Y(_019_));
 sky130_fd_sc_hd__mux2_1 _109_ (.A0(_019_),
    .A1(net86),
    .S(_070_),
    .X(_001_));
 sky130_fd_sc_hd__a21o_2 _110_ (.A1(\u_sar.state[0] ),
    .A2(net80),
    .B1(_063_),
    .X(_002_));
 sky130_fd_sc_hd__and3_2 _111_ (.A(_065_),
    .B(_068_),
    .C(_073_),
    .X(_076_));
 sky130_fd_sc_hd__or3b_2 _112_ (.A(_068_),
    .B(_072_),
    .C_N(_069_),
    .X(_077_));
 sky130_fd_sc_hd__nor2_2 _113_ (.A(_053_),
    .B(net47),
    .Y(_078_));
 sky130_fd_sc_hd__and4_2 _114_ (.A(_052_),
    .B(_069_),
    .C(_073_),
    .D(_078_),
    .X(_079_));
 sky130_fd_sc_hd__o21a_2 _115_ (.A1(net92),
    .A2(_079_),
    .B1(_077_),
    .X(_003_));
 sky130_fd_sc_hd__and4_2 _116_ (.A(_052_),
    .B(_053_),
    .C(net47),
    .D(_076_),
    .X(_080_));
 sky130_fd_sc_hd__nand2b_2 _117_ (.A_N(net1),
    .B(_079_),
    .Y(_081_));
 sky130_fd_sc_hd__a31o_2 _118_ (.A1(net99),
    .A2(_077_),
    .A3(_081_),
    .B1(_080_),
    .X(_004_));
 sky130_fd_sc_hd__nand2_2 _119_ (.A(net102),
    .B(net47),
    .Y(_029_));
 sky130_fd_sc_hd__nor2_2 _120_ (.A(net46),
    .B(_029_),
    .Y(_030_));
 sky130_fd_sc_hd__or3b_2 _121_ (.A(net1),
    .B(_072_),
    .C_N(_069_),
    .X(_031_));
 sky130_fd_sc_hd__or4b_2 _122_ (.A(net46),
    .B(_031_),
    .C(net102),
    .D_N(net47),
    .X(_032_));
 sky130_fd_sc_hd__a32o_2 _123_ (.A1(net98),
    .A2(_077_),
    .A3(_032_),
    .B1(_030_),
    .B2(_076_),
    .X(_005_));
 sky130_fd_sc_hd__or3_2 _124_ (.A(net46),
    .B(_029_),
    .C(_031_),
    .X(_033_));
 sky130_fd_sc_hd__a32o_2 _125_ (.A1(net101),
    .A2(_077_),
    .A3(_033_),
    .B1(_054_),
    .B2(_076_),
    .X(_006_));
 sky130_fd_sc_hd__and3_2 _126_ (.A(net46),
    .B(_076_),
    .C(_078_),
    .X(_034_));
 sky130_fd_sc_hd__or3_2 _127_ (.A(net102),
    .B(net48),
    .C(_031_),
    .X(_035_));
 sky130_fd_sc_hd__a31o_2 _128_ (.A1(net96),
    .A2(_077_),
    .A3(_035_),
    .B1(_034_),
    .X(_007_));
 sky130_fd_sc_hd__nand4_2 _129_ (.A(net93),
    .B(_053_),
    .C(net48),
    .D(_076_),
    .Y(_036_));
 sky130_fd_sc_hd__o41ai_2 _130_ (.A1(_052_),
    .A2(_053_),
    .A3(net48),
    .A4(_031_),
    .B1(net11),
    .Y(_037_));
 sky130_fd_sc_hd__a21boi_2 _131_ (.A1(_036_),
    .A2(_037_),
    .B1_N(_077_),
    .Y(_008_));
 sky130_fd_sc_hd__and4_2 _132_ (.A(net46),
    .B(\u_sar.bit_idx[0] ),
    .C(net48),
    .D(_076_),
    .X(_038_));
 sky130_fd_sc_hd__or4b_2 _133_ (.A(_052_),
    .B(_031_),
    .C(\u_sar.bit_idx[0] ),
    .D_N(net47),
    .X(_039_));
 sky130_fd_sc_hd__a31o_2 _134_ (.A1(net95),
    .A2(_077_),
    .A3(_039_),
    .B1(_038_),
    .X(_009_));
 sky130_fd_sc_hd__and3_2 _135_ (.A(_060_),
    .B(_065_),
    .C(_073_),
    .X(_040_));
 sky130_fd_sc_hd__or3_2 _136_ (.A(_052_),
    .B(_029_),
    .C(_031_),
    .X(_041_));
 sky130_fd_sc_hd__a31o_2 _137_ (.A1(net97),
    .A2(_077_),
    .A3(_041_),
    .B1(_040_),
    .X(_010_));
 sky130_fd_sc_hd__and2b_2 _138_ (.A_N(net26),
    .B(net17),
    .X(_042_));
 sky130_fd_sc_hd__a31o_2 _139_ (.A1(net1),
    .A2(net92),
    .A3(net26),
    .B1(_042_),
    .X(_011_));
 sky130_fd_sc_hd__mux2_1 _140_ (.A0(net89),
    .A1(net7),
    .S(net26),
    .X(_012_));
 sky130_fd_sc_hd__mux2_1 _141_ (.A0(net84),
    .A1(net8),
    .S(net26),
    .X(_013_));
 sky130_fd_sc_hd__mux2_1 _142_ (.A0(net73),
    .A1(net9),
    .S(net26),
    .X(_014_));
 sky130_fd_sc_hd__mux2_1 _143_ (.A0(net87),
    .A1(net10),
    .S(_000_),
    .X(_015_));
 sky130_fd_sc_hd__mux2_1 _144_ (.A0(net82),
    .A1(net11),
    .S(_000_),
    .X(_016_));
 sky130_fd_sc_hd__mux2_1 _145_ (.A0(net78),
    .A1(net12),
    .S(net26),
    .X(_017_));
 sky130_fd_sc_hd__mux2_1 _146_ (.A0(net75),
    .A1(net13),
    .S(net26),
    .X(_018_));
 sky130_fd_sc_hd__a21o_2 _147_ (.A1(net50),
    .A2(_074_),
    .B1(_040_),
    .X(_020_));
 sky130_fd_sc_hd__o21ai_2 _148_ (.A1(_068_),
    .A2(_040_),
    .B1(_064_),
    .Y(_043_));
 sky130_fd_sc_hd__nand2_2 _149_ (.A(\u_sar.state[1] ),
    .B(net102),
    .Y(_044_));
 sky130_fd_sc_hd__mux2_1 _150_ (.A0(_044_),
    .A1(net49),
    .S(_043_),
    .X(_021_));
 sky130_fd_sc_hd__or3b_2 _151_ (.A(_054_),
    .B(_056_),
    .C_N(_029_),
    .X(_045_));
 sky130_fd_sc_hd__mux2_1 _152_ (.A0(_045_),
    .A1(net47),
    .S(_043_),
    .X(_022_));
 sky130_fd_sc_hd__o211ai_2 _153_ (.A1(_068_),
    .A2(_040_),
    .B1(_054_),
    .C1(_064_),
    .Y(_046_));
 sky130_fd_sc_hd__a21o_2 _154_ (.A1(net46),
    .A2(_046_),
    .B1(_040_),
    .X(_023_));
 sky130_fd_sc_hd__nand2_2 _155_ (.A(\u_sar.phase ),
    .B(_056_),
    .Y(_047_));
 sky130_fd_sc_hd__o21ai_2 _156_ (.A1(_040_),
    .A2(_047_),
    .B1(_064_),
    .Y(_024_));
 sky130_fd_sc_hd__or3_2 _157_ (.A(\u_sar.scount[0] ),
    .B(_066_),
    .C(_075_),
    .X(_048_));
 sky130_fd_sc_hd__a21bo_2 _158_ (.A1(net91),
    .A2(_061_),
    .B1_N(_048_),
    .X(_025_));
 sky130_fd_sc_hd__a211o_2 _159_ (.A1(_057_),
    .A2(_060_),
    .B1(_066_),
    .C1(_075_),
    .X(_049_));
 sky130_fd_sc_hd__a21bo_2 _160_ (.A1(net77),
    .A2(_048_),
    .B1_N(_049_),
    .X(_026_));
 sky130_fd_sc_hd__nor3b_2 _161_ (.A(_066_),
    .B(_075_),
    .C_N(_058_),
    .Y(_050_));
 sky130_fd_sc_hd__a22o_2 _162_ (.A1(net94),
    .A2(_049_),
    .B1(_050_),
    .B2(net51),
    .X(_027_));
 sky130_fd_sc_hd__a21o_2 _163_ (.A1(\u_sar.scount[3] ),
    .A2(_058_),
    .B1(_061_),
    .X(_051_));
 sky130_fd_sc_hd__o2bb2a_2 _164_ (.A1_N(_019_),
    .A2_N(_051_),
    .B1(_050_),
    .B2(net100),
    .X(_028_));
 sky130_fd_sc_hd__dfrtp_2 _165_ (.CLK(clknet_3_0__leaf_clk),
    .D(_001_),
    .RESET_B(net53),
    .Q(net14));
 sky130_fd_sc_hd__dfrtp_2 _166_ (.CLK(clknet_3_1__leaf_clk),
    .D(net81),
    .RESET_B(net53),
    .Q(net5));
 sky130_fd_sc_hd__dfrtp_2 _167_ (.CLK(clknet_3_5__leaf_clk),
    .D(_003_),
    .RESET_B(net55),
    .Q(net6));
 sky130_fd_sc_hd__dfrtp_2 _168_ (.CLK(clknet_3_5__leaf_clk),
    .D(_004_),
    .RESET_B(net55),
    .Q(net7));
 sky130_fd_sc_hd__dfrtp_2 _169_ (.CLK(clknet_3_4__leaf_clk),
    .D(_005_),
    .RESET_B(net57),
    .Q(net8));
 sky130_fd_sc_hd__dfrtp_2 _170_ (.CLK(clknet_3_6__leaf_clk),
    .D(_006_),
    .RESET_B(net56),
    .Q(net9));
 sky130_fd_sc_hd__dfrtp_2 _171_ (.CLK(clknet_3_5__leaf_clk),
    .D(_007_),
    .RESET_B(net55),
    .Q(net10));
 sky130_fd_sc_hd__dfrtp_2 _172_ (.CLK(clknet_3_4__leaf_clk),
    .D(_008_),
    .RESET_B(net57),
    .Q(net11));
 sky130_fd_sc_hd__dfrtp_2 _173_ (.CLK(clknet_3_4__leaf_clk),
    .D(_009_),
    .RESET_B(net57),
    .Q(net12));
 sky130_fd_sc_hd__dfrtp_2 _174_ (.CLK(clknet_3_1__leaf_clk),
    .D(_010_),
    .RESET_B(net57),
    .Q(net13));
 sky130_fd_sc_hd__dfrtp_2 _175_ (.CLK(clknet_3_6__leaf_clk),
    .D(_011_),
    .RESET_B(net55),
    .Q(net17));
 sky130_fd_sc_hd__dfrtp_2 _176_ (.CLK(clknet_3_7__leaf_clk),
    .D(net90),
    .RESET_B(net55),
    .Q(net18));
 sky130_fd_sc_hd__dfrtp_2 _177_ (.CLK(clknet_3_4__leaf_clk),
    .D(net85),
    .RESET_B(net55),
    .Q(net19));
 sky130_fd_sc_hd__dfrtp_2 _178_ (.CLK(clknet_3_3__leaf_clk),
    .D(net74),
    .RESET_B(net56),
    .Q(net20));
 sky130_fd_sc_hd__dfrtp_2 _179_ (.CLK(clknet_3_7__leaf_clk),
    .D(net88),
    .RESET_B(net55),
    .Q(net21));
 sky130_fd_sc_hd__dfrtp_2 _180_ (.CLK(clknet_3_6__leaf_clk),
    .D(net83),
    .RESET_B(net56),
    .Q(net22));
 sky130_fd_sc_hd__dfrtp_2 _181_ (.CLK(clknet_3_6__leaf_clk),
    .D(net79),
    .RESET_B(net56),
    .Q(net23));
 sky130_fd_sc_hd__dfrtp_2 _182_ (.CLK(clknet_3_3__leaf_clk),
    .D(net76),
    .RESET_B(net54),
    .Q(net24));
 sky130_fd_sc_hd__dfrtp_2 _183_ (.CLK(clknet_3_0__leaf_clk),
    .D(_019_),
    .RESET_B(net53),
    .Q(\u_sar.state[0] ));
 sky130_fd_sc_hd__dfrtp_2 _184_ (.CLK(clknet_3_2__leaf_clk),
    .D(_020_),
    .RESET_B(net52),
    .Q(\u_sar.state[1] ));
 sky130_fd_sc_hd__dfstp_2 _185_ (.CLK(clknet_3_1__leaf_clk),
    .D(_021_),
    .SET_B(net54),
    .Q(\u_sar.bit_idx[0] ));
 sky130_fd_sc_hd__dfstp_2 _186_ (.CLK(clknet_3_1__leaf_clk),
    .D(_022_),
    .SET_B(net54),
    .Q(\u_sar.bit_idx[1] ));
 sky130_fd_sc_hd__dfstp_2 _187_ (.CLK(clknet_3_3__leaf_clk),
    .D(_023_),
    .SET_B(net54),
    .Q(\u_sar.bit_idx[2] ));
 sky130_fd_sc_hd__dfrtp_2 _188_ (.CLK(clknet_3_2__leaf_clk),
    .D(_024_),
    .RESET_B(net54),
    .Q(\u_sar.phase ));
 sky130_fd_sc_hd__dfrtp_2 _189_ (.CLK(clknet_3_2__leaf_clk),
    .D(_025_),
    .RESET_B(net52),
    .Q(\u_sar.scount[0] ));
 sky130_fd_sc_hd__dfrtp_2 _190_ (.CLK(clknet_3_2__leaf_clk),
    .D(_026_),
    .RESET_B(net52),
    .Q(\u_sar.scount[1] ));
 sky130_fd_sc_hd__dfrtp_2 _191_ (.CLK(clknet_3_0__leaf_clk),
    .D(_027_),
    .RESET_B(net53),
    .Q(\u_sar.scount[2] ));
 sky130_fd_sc_hd__dfrtp_2 _192_ (.CLK(clknet_3_0__leaf_clk),
    .D(_028_),
    .RESET_B(net53),
    .Q(\u_sar.scount[3] ));
 sky130_fd_sc_hd__dfrtp_2 _193_ (.CLK(clknet_3_7__leaf_clk),
    .D(net3),
    .RESET_B(net55),
    .Q(\u_sar.start_sync[0] ));
 sky130_fd_sc_hd__dfrtp_2 _194_ (.CLK(clknet_3_5__leaf_clk),
    .D(net72),
    .RESET_B(net58),
    .Q(\u_sar.start_sync[1] ));
 sky130_fd_sc_hd__dfrtp_2 _195_ (.CLK(clknet_3_3__leaf_clk),
    .D(net26),
    .RESET_B(net54),
    .Q(done));
 sky130_fd_sc_hd__buf_2 _210_ (.A(busy),
    .X(net15));
 sky130_fd_sc_hd__buf_2 _211_ (.A(done),
    .X(net16));
 sky130_fd_sc_hd__clkbuf_16 clkbuf_0_clk (.A(clk),
    .X(clknet_0_clk));
 sky130_fd_sc_hd__clkbuf_16 clkbuf_3_0__f_clk (.A(clknet_0_clk),
    .X(clknet_3_0__leaf_clk));
 sky130_fd_sc_hd__clkbuf_16 clkbuf_3_1__f_clk (.A(clknet_0_clk),
    .X(clknet_3_1__leaf_clk));
 sky130_fd_sc_hd__clkbuf_16 clkbuf_3_2__f_clk (.A(clknet_0_clk),
    .X(clknet_3_2__leaf_clk));
 sky130_fd_sc_hd__clkbuf_16 clkbuf_3_3__f_clk (.A(clknet_0_clk),
    .X(clknet_3_3__leaf_clk));
 sky130_fd_sc_hd__clkbuf_16 clkbuf_3_4__f_clk (.A(clknet_0_clk),
    .X(clknet_3_4__leaf_clk));
 sky130_fd_sc_hd__clkbuf_16 clkbuf_3_5__f_clk (.A(clknet_0_clk),
    .X(clknet_3_5__leaf_clk));
 sky130_fd_sc_hd__clkbuf_16 clkbuf_3_6__f_clk (.A(clknet_0_clk),
    .X(clknet_3_6__leaf_clk));
 sky130_fd_sc_hd__clkbuf_16 clkbuf_3_7__f_clk (.A(clknet_0_clk),
    .X(clknet_3_7__leaf_clk));
 sky130_fd_sc_hd__clkbuf_4 clkload0 (.A(clknet_3_0__leaf_clk));
 sky130_fd_sc_hd__clkbuf_4 clkload1 (.A(clknet_3_2__leaf_clk));
 sky130_fd_sc_hd__clkbuf_4 clkload2 (.A(clknet_3_3__leaf_clk));
 sky130_fd_sc_hd__clkbuf_4 clkload3 (.A(clknet_3_4__leaf_clk));
 sky130_fd_sc_hd__clkbuf_4 clkload4 (.A(clknet_3_5__leaf_clk));
 sky130_fd_sc_hd__clkbuf_4 clkload5 (.A(clknet_3_6__leaf_clk));
 sky130_fd_sc_hd__clkbuf_4 clkload6 (.A(clknet_3_7__leaf_clk));
 sky130_fd_sc_hd__buf_1 fanout26 (.A(_000_),
    .X(net26));
 sky130_fd_sc_hd__clkdlybuf4s25_1 fanout46 (.A(\u_sar.bit_idx[2] ),
    .X(net46));
 sky130_fd_sc_hd__buf_1 fanout47 (.A(\u_sar.bit_idx[1] ),
    .X(net47));
 sky130_fd_sc_hd__clkdlybuf4s25_1 fanout48 (.A(\u_sar.bit_idx[1] ),
    .X(net48));
 sky130_fd_sc_hd__buf_1 fanout49 (.A(\u_sar.bit_idx[0] ),
    .X(net49));
 sky130_fd_sc_hd__clkdlybuf4s25_1 fanout50 (.A(\u_sar.state[1] ),
    .X(net50));
 sky130_fd_sc_hd__clkdlybuf4s25_1 fanout51 (.A(\u_sar.state[0] ),
    .X(net51));
 sky130_fd_sc_hd__clkdlybuf4s25_1 fanout52 (.A(net58),
    .X(net52));
 sky130_fd_sc_hd__clkdlybuf4s25_1 fanout54 (.A(net58),
    .X(net54));
 sky130_fd_sc_hd__buf_1 fanout55 (.A(net58),
    .X(net55));
 sky130_fd_sc_hd__clkdlybuf4s25_1 fanout56 (.A(net58),
    .X(net56));
 sky130_fd_sc_hd__clkdlybuf4s25_1 fanout58 (.A(net2),
    .X(net58));
 sky130_fd_sc_hd__dlygate4sd3_1 hold100 (.A(\u_sar.scount[3] ),
    .X(net100));
 sky130_fd_sc_hd__dlygate4sd3_1 hold101 (.A(net9),
    .X(net101));
 sky130_fd_sc_hd__dlygate4sd3_1 hold72 (.A(\u_sar.start_sync[0] ),
    .X(net72));
 sky130_fd_sc_hd__dlygate4sd3_1 hold73 (.A(net20),
    .X(net73));
 sky130_fd_sc_hd__dlygate4sd3_1 hold74 (.A(_014_),
    .X(net74));
 sky130_fd_sc_hd__dlygate4sd3_1 hold75 (.A(net24),
    .X(net75));
 sky130_fd_sc_hd__dlygate4sd3_1 hold76 (.A(_018_),
    .X(net76));
 sky130_fd_sc_hd__dlygate4sd3_1 hold77 (.A(\u_sar.scount[1] ),
    .X(net77));
 sky130_fd_sc_hd__dlygate4sd3_1 hold78 (.A(net23),
    .X(net78));
 sky130_fd_sc_hd__dlygate4sd3_1 hold79 (.A(_017_),
    .X(net79));
 sky130_fd_sc_hd__dlygate4sd3_1 hold80 (.A(net5),
    .X(net80));
 sky130_fd_sc_hd__dlygate4sd3_1 hold81 (.A(_002_),
    .X(net81));
 sky130_fd_sc_hd__dlygate4sd3_1 hold82 (.A(net22),
    .X(net82));
 sky130_fd_sc_hd__dlygate4sd3_1 hold83 (.A(_016_),
    .X(net83));
 sky130_fd_sc_hd__dlygate4sd3_1 hold84 (.A(net19),
    .X(net84));
 sky130_fd_sc_hd__dlygate4sd3_1 hold85 (.A(_013_),
    .X(net85));
 sky130_fd_sc_hd__dlygate4sd3_1 hold86 (.A(net14),
    .X(net86));
 sky130_fd_sc_hd__dlygate4sd3_1 hold87 (.A(net21),
    .X(net87));
 sky130_fd_sc_hd__dlygate4sd3_1 hold88 (.A(_015_),
    .X(net88));
 sky130_fd_sc_hd__dlygate4sd3_1 hold89 (.A(net18),
    .X(net89));
 sky130_fd_sc_hd__dlygate4sd3_1 hold90 (.A(_012_),
    .X(net90));
 sky130_fd_sc_hd__dlygate4sd3_1 hold91 (.A(\u_sar.scount[0] ),
    .X(net91));
 sky130_fd_sc_hd__dlygate4sd3_1 hold92 (.A(net6),
    .X(net92));
 sky130_fd_sc_hd__dlygate4sd3_1 hold93 (.A(\u_sar.bit_idx[2] ),
    .X(net93));
 sky130_fd_sc_hd__dlygate4sd3_1 hold94 (.A(\u_sar.scount[2] ),
    .X(net94));
 sky130_fd_sc_hd__dlygate4sd3_1 hold95 (.A(net12),
    .X(net95));
 sky130_fd_sc_hd__dlygate4sd3_1 hold96 (.A(net10),
    .X(net96));
 sky130_fd_sc_hd__dlygate4sd3_1 hold97 (.A(net13),
    .X(net97));
 sky130_fd_sc_hd__dlygate4sd3_1 hold98 (.A(net8),
    .X(net98));
 sky130_fd_sc_hd__dlygate4sd3_1 hold99 (.A(net7),
    .X(net99));
 sky130_fd_sc_hd__clkdlybuf4s25_1 input1 (.A(cmp),
    .X(net1));
 sky130_fd_sc_hd__clkdlybuf4s25_1 input2 (.A(rst_n),
    .X(net2));
 sky130_fd_sc_hd__clkdlybuf4s25_1 input3 (.A(ui_in[0]),
    .X(net3));
 sky130_fd_sc_hd__clkdlybuf4s25_1 input4 (.A(ui_in[1]),
    .X(net4));
 sky130_fd_sc_hd__clkbuf_2 load_slew53 (.A(net52),
    .X(net53));
 sky130_fd_sc_hd__clkbuf_2 load_slew57 (.A(net56),
    .X(net57));
 sky130_fd_sc_hd__clkbuf_4 max_cap102 (.A(net49),
    .X(net102));
 sky130_fd_sc_hd__buf_1 output10 (.A(net10),
    .X(net45));
 sky130_fd_sc_hd__buf_1 output11 (.A(net11),
    .X(net44));
 sky130_fd_sc_hd__buf_1 output12 (.A(net12),
    .X(net43));
 sky130_fd_sc_hd__buf_1 output13 (.A(net13),
    .X(net42));
 sky130_fd_sc_hd__buf_1 output14 (.A(net14),
    .X(net41));
 sky130_fd_sc_hd__buf_1 output15 (.A(net15),
    .X(net25));
 sky130_fd_sc_hd__buf_1 output16 (.A(net16),
    .X(net27));
 sky130_fd_sc_hd__buf_1 output17 (.A(net17),
    .X(net40));
 sky130_fd_sc_hd__buf_1 output18 (.A(net18),
    .X(net39));
 sky130_fd_sc_hd__buf_1 output19 (.A(net19),
    .X(net38));
 sky130_fd_sc_hd__buf_1 output20 (.A(net20),
    .X(net37));
 sky130_fd_sc_hd__buf_1 output21 (.A(net21),
    .X(net36));
 sky130_fd_sc_hd__buf_1 output22 (.A(net22),
    .X(net35));
 sky130_fd_sc_hd__buf_1 output23 (.A(net23),
    .X(net34));
 sky130_fd_sc_hd__buf_1 output24 (.A(net24),
    .X(net33));
 sky130_fd_sc_hd__buf_1 output5 (.A(net5),
    .X(net32));
 sky130_fd_sc_hd__buf_1 output6 (.A(net6),
    .X(net31));
 sky130_fd_sc_hd__buf_1 output7 (.A(net7),
    .X(net30));
 sky130_fd_sc_hd__buf_1 output8 (.A(net8),
    .X(net29));
 sky130_fd_sc_hd__buf_1 output9 (.A(net9),
    .X(net28));
 sky130_fd_sc_hd__conb_1 sar_digital (.LO(net));
 sky130_fd_sc_hd__conb_1 sar_digital_59 (.LO(net59));
 sky130_fd_sc_hd__conb_1 sar_digital_60 (.LO(net60));
 sky130_fd_sc_hd__conb_1 sar_digital_61 (.LO(net61));
 sky130_fd_sc_hd__conb_1 sar_digital_62 (.LO(net62));
 sky130_fd_sc_hd__conb_1 sar_digital_63 (.LO(net63));
 sky130_fd_sc_hd__conb_1 sar_digital_64 (.LO(net64));
 sky130_fd_sc_hd__conb_1 sar_digital_65 (.LO(net65));
 sky130_fd_sc_hd__conb_1 sar_digital_66 (.LO(net66));
 sky130_fd_sc_hd__conb_1 sar_digital_67 (.LO(net67));
 sky130_fd_sc_hd__conb_1 sar_digital_68 (.LO(net68));
 sky130_fd_sc_hd__conb_1 sar_digital_69 (.LO(net69));
 sky130_fd_sc_hd__conb_1 sar_digital_70 (.HI(net70));
 sky130_fd_sc_hd__conb_1 sar_digital_71 (.HI(net71));
 sky130_fd_sc_hd__clkbuf_4 wire25 (.A(net25),
    .X(uio_out[0]));
 sky130_fd_sc_hd__clkbuf_4 wire27 (.A(net27),
    .X(uio_out[1]));
 sky130_fd_sc_hd__clkbuf_4 wire28 (.A(net28),
    .X(dac[3]));
 sky130_fd_sc_hd__clkbuf_4 wire29 (.A(net29),
    .X(dac[2]));
 sky130_fd_sc_hd__clkbuf_4 wire30 (.A(net30),
    .X(dac[1]));
 sky130_fd_sc_hd__clkbuf_4 wire31 (.A(net31),
    .X(dac[0]));
 sky130_fd_sc_hd__clkbuf_4 wire32 (.A(net32),
    .X(cmp_clk));
 sky130_fd_sc_hd__clkbuf_4 wire33 (.A(net33),
    .X(uo_out[7]));
 sky130_fd_sc_hd__clkbuf_4 wire34 (.A(net34),
    .X(uo_out[6]));
 sky130_fd_sc_hd__clkbuf_4 wire35 (.A(net35),
    .X(uo_out[5]));
 sky130_fd_sc_hd__clkbuf_4 wire36 (.A(net36),
    .X(uo_out[4]));
 sky130_fd_sc_hd__clkbuf_4 wire37 (.A(net37),
    .X(uo_out[3]));
 sky130_fd_sc_hd__clkbuf_4 wire38 (.A(net38),
    .X(uo_out[2]));
 sky130_fd_sc_hd__clkbuf_4 wire39 (.A(net39),
    .X(uo_out[1]));
 sky130_fd_sc_hd__clkbuf_4 wire40 (.A(net40),
    .X(uo_out[0]));
 sky130_fd_sc_hd__clkbuf_4 wire41 (.A(net41),
    .X(sample));
 sky130_fd_sc_hd__clkbuf_4 wire42 (.A(net42),
    .X(dac[7]));
 sky130_fd_sc_hd__clkbuf_4 wire43 (.A(net43),
    .X(dac[6]));
 sky130_fd_sc_hd__clkbuf_4 wire44 (.A(net44),
    .X(dac[5]));
 sky130_fd_sc_hd__clkbuf_4 wire45 (.A(net45),
    .X(dac[4]));
 assign uio_oe[0] = net70;
 assign uio_oe[1] = net71;
 assign uio_oe[2] = net;
 assign uio_oe[3] = net59;
 assign uio_oe[4] = net60;
 assign uio_oe[5] = net61;
 assign uio_oe[6] = net62;
 assign uio_oe[7] = net63;
 assign uio_out[2] = net64;
 assign uio_out[3] = net65;
 assign uio_out[4] = net66;
 assign uio_out[5] = net67;
 assign uio_out[6] = net68;
 assign uio_out[7] = net69;
endmodule
