module exp_mulr (a_signed,
    b_signed,
    clk,
    a,
    b,
    p_out);
 input a_signed;
 input b_signed;
 input clk;
 input [7:0] a;
 input [7:0] b;
 output [17:0] p_out;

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
 wire _082_;
 wire _083_;
 wire _084_;
 wire _085_;
 wire _086_;
 wire _087_;
 wire _088_;
 wire _089_;
 wire _090_;
 wire _091_;
 wire _092_;
 wire _093_;
 wire _094_;
 wire _095_;
 wire _096_;
 wire _097_;
 wire _098_;
 wire _099_;
 wire _100_;
 wire _101_;
 wire _102_;
 wire _103_;
 wire _104_;
 wire _105_;
 wire _106_;
 wire _107_;
 wire _108_;
 wire _109_;
 wire _110_;
 wire _111_;
 wire _112_;
 wire _113_;
 wire _114_;
 wire _115_;
 wire _116_;
 wire _117_;
 wire _118_;
 wire _119_;
 wire _120_;
 wire _121_;
 wire _122_;
 wire _123_;
 wire _125_;
 wire _127_;
 wire _128_;
 wire _131_;
 wire _132_;
 wire _133_;
 wire _134_;
 wire _135_;
 wire _136_;
 wire _139_;
 wire _142_;
 wire _143_;
 wire _144_;
 wire _145_;
 wire _146_;
 wire _147_;
 wire _148_;
 wire _149_;
 wire _150_;
 wire _151_;
 wire _152_;
 wire _153_;
 wire _154_;
 wire _155_;
 wire _156_;
 wire _157_;
 wire _158_;
 wire _159_;
 wire _160_;
 wire _161_;
 wire _162_;
 wire _163_;
 wire _164_;
 wire _165_;
 wire _166_;
 wire _167_;
 wire _183_;
 wire _187_;
 wire _188_;
 wire _189_;
 wire _190_;
 wire _191_;
 wire _192_;
 wire _193_;
 wire _194_;
 wire _195_;
 wire _196_;
 wire _197_;
 wire _198_;
 wire _199_;
 wire _200_;
 wire _201_;
 wire _202_;
 wire _203_;
 wire _204_;
 wire _205_;
 wire _206_;
 wire _207_;
 wire _208_;
 wire _209_;
 wire _210_;
 wire _211_;
 wire _212_;
 wire _213_;
 wire _214_;
 wire _215_;
 wire _216_;
 wire _217_;
 wire _218_;
 wire _219_;
 wire _220_;
 wire _221_;
 wire _222_;
 wire _223_;
 wire _224_;
 wire _225_;
 wire _226_;
 wire _227_;
 wire _228_;
 wire _229_;
 wire _230_;
 wire _231_;
 wire _232_;
 wire _233_;
 wire _234_;
 wire _235_;
 wire _236_;
 wire _237_;
 wire _238_;
 wire _239_;
 wire _240_;
 wire _241_;
 wire _242_;
 wire _243_;
 wire _244_;
 wire _245_;
 wire _246_;
 wire _247_;
 wire _248_;
 wire _249_;
 wire _250_;
 wire _251_;
 wire _252_;
 wire _253_;
 wire _254_;
 wire _255_;
 wire _256_;
 wire _257_;
 wire _258_;
 wire _259_;
 wire _260_;
 wire _261_;
 wire _262_;
 wire _263_;
 wire _264_;
 wire _265_;
 wire _266_;
 wire _267_;
 wire _268_;
 wire _269_;
 wire _270_;
 wire _271_;
 wire _272_;
 wire _273_;
 wire _274_;
 wire _275_;
 wire _276_;
 wire _277_;
 wire _278_;
 wire _279_;
 wire _280_;
 wire _281_;
 wire _282_;
 wire _283_;
 wire _284_;
 wire _285_;
 wire _286_;
 wire _287_;
 wire _288_;
 wire _289_;
 wire _290_;
 wire _291_;
 wire _292_;
 wire _293_;
 wire _294_;
 wire _295_;
 wire _296_;
 wire _297_;
 wire _298_;
 wire _299_;
 wire _300_;
 wire _301_;
 wire _302_;
 wire _303_;
 wire _304_;
 wire _305_;
 wire _306_;
 wire _307_;
 wire _308_;
 wire _309_;
 wire _310_;
 wire _311_;
 wire _312_;
 wire _313_;
 wire _314_;
 wire _315_;
 wire _316_;
 wire _317_;
 wire _318_;
 wire _319_;
 wire _320_;
 wire _321_;
 wire _322_;
 wire _323_;
 wire _324_;
 wire _325_;
 wire _326_;
 wire _327_;
 wire _328_;
 wire _329_;
 wire _330_;
 wire _331_;
 wire _332_;
 wire _333_;
 wire _334_;
 wire _335_;
 wire _336_;
 wire _337_;
 wire _338_;
 wire _339_;
 wire _340_;
 wire _341_;
 wire _342_;
 wire _343_;
 wire _344_;
 wire _345_;
 wire _346_;
 wire _347_;
 wire _348_;
 wire _349_;
 wire _350_;
 wire _351_;
 wire _352_;
 wire _353_;
 wire _354_;
 wire _355_;
 wire _356_;
 wire _357_;
 wire _358_;
 wire _359_;
 wire _360_;
 wire _361_;
 wire _362_;
 wire _363_;
 wire _364_;
 wire _365_;
 wire _366_;
 wire _367_;
 wire _368_;
 wire _369_;
 wire _370_;
 wire _371_;
 wire _372_;
 wire _373_;
 wire _374_;
 wire _375_;
 wire _376_;
 wire _377_;
 wire _378_;
 wire _379_;
 wire _380_;
 wire _381_;
 wire _382_;
 wire _383_;
 wire _384_;
 wire _385_;
 wire _386_;
 wire _387_;
 wire _388_;
 wire _389_;
 wire _390_;
 wire _391_;
 wire _392_;
 wire _393_;
 wire _394_;
 wire _395_;
 wire _396_;
 wire _397_;
 wire _398_;
 wire _399_;
 wire _400_;
 wire _401_;
 wire _402_;
 wire _403_;
 wire _404_;
 wire _405_;
 wire _406_;
 wire _407_;
 wire _408_;
 wire _409_;
 wire _410_;
 wire _411_;
 wire net1;
 wire net2;
 wire net3;
 wire net4;
 wire net5;
 wire net6;
 wire net7;
 wire net8;
 wire net9;
 wire net10;
 wire net11;
 wire net12;
 wire net13;
 wire net14;
 wire net15;
 wire net16;
 wire net17;
 wire net18;
 wire \p[0] ;
 wire \p[10] ;
 wire \p[11] ;
 wire \p[12] ;
 wire \p[13] ;
 wire \p[14] ;
 wire \p[15] ;
 wire \p[16] ;
 wire \p[17] ;
 wire \p[1] ;
 wire \p[2] ;
 wire \p[3] ;
 wire \p[4] ;
 wire \p[5] ;
 wire \p[6] ;
 wire \p[7] ;
 wire \p[8] ;
 wire \p[9] ;
 wire net19;
 wire net20;
 wire net21;
 wire net22;
 wire net23;
 wire net24;
 wire net25;
 wire net26;
 wire net27;
 wire net28;
 wire net29;
 wire net30;
 wire net31;
 wire net32;
 wire net33;
 wire net34;
 wire net35;
 wire net36;
 wire \ra[0] ;
 wire \ra[1] ;
 wire \ra[2] ;
 wire \ra[3] ;
 wire \ra[4] ;
 wire \ra[5] ;
 wire \ra[6] ;
 wire \ra[7] ;
 wire \ra[8] ;
 wire \rb[0] ;
 wire \rb[1] ;
 wire \rb[2] ;
 wire \rb[3] ;
 wire \rb[4] ;
 wire \rb[5] ;
 wire \rb[6] ;
 wire \rb[7] ;
 wire \rb[8] ;
 wire net95;
 wire net99;
 wire net96;
 wire net97;
 wire net98;
 wire net100;
 wire net101;
 wire net102;
 wire net103;
 wire net104;
 wire net105;
 wire net106;
 wire net107;
 wire net115;
 wire net108;
 wire net109;
 wire net110;
 wire net111;
 wire net112;
 wire net113;
 wire net114;
 wire net116;
 wire net118;
 wire net117;
 wire net119;
 wire net120;
 wire net123;
 wire net121;
 wire net122;
 wire net124;
 wire net126;
 wire net125;
 wire net127;
 wire net129;
 wire net130;
 wire net132;
 wire net139;
 wire net133;
 wire net134;
 wire net136;
 wire net135;
 wire net138;
 wire net137;
 wire net141;
 wire net140;
 wire net145;
 wire net142;
 wire net143;
 wire net144;
 wire net146;
 wire net147;
 wire net151;
 wire net152;
 wire net153;
 wire net155;
 wire net156;
 wire clknet_0_clk;
 wire net94;
 wire net128;
 wire net131;
 wire net148;
 wire net149;
 wire net150;
 wire net154;
 wire clknet_2_0__leaf_clk;
 wire clknet_2_1__leaf_clk;
 wire clknet_2_2__leaf_clk;
 wire clknet_2_3__leaf_clk;
 wire net157;
 wire net158;
 wire net159;
 wire net168;
 wire net172;
 wire net174;
 wire net175;

 AOI21_X1 _413_ (.A(_118_),
    .B1(_119_),
    .B2(_120_),
    .ZN(_125_));
 INV_X1 _415_ (.A(_116_),
    .ZN(_127_));
 INV_X1 _416_ (.A(_094_),
    .ZN(_128_));
 OAI21_X1 _419_ (.A(_117_),
    .B1(_100_),
    .B2(_101_),
    .ZN(_131_));
 NAND3_X1 _420_ (.A1(_127_),
    .A2(_128_),
    .A3(_131_),
    .ZN(_132_));
 INV_X1 _421_ (.A(_100_),
    .ZN(_133_));
 NAND2_X1 _422_ (.A1(_095_),
    .A2(_116_),
    .ZN(_134_));
 NAND3_X1 _423_ (.A1(_133_),
    .A2(_128_),
    .A3(_134_),
    .ZN(_135_));
 INV_X1 _424_ (.A(_122_),
    .ZN(_136_));
 AOI211_X2 _427_ (.A(_112_),
    .B(_110_),
    .C1(_091_),
    .C2(_113_),
    .ZN(_139_));
 OAI21_X2 _430_ (.A(_123_),
    .B1(_111_),
    .B2(net158),
    .ZN(_142_));
 OAI21_X2 _431_ (.A(_136_),
    .B1(_139_),
    .B2(_142_),
    .ZN(_143_));
 OAI221_X2 _432_ (.A(_132_),
    .B1(_143_),
    .B2(_135_),
    .C1(net119),
    .C2(net120),
    .ZN(_144_));
 NAND2_X1 _433_ (.A1(_119_),
    .A2(_121_),
    .ZN(_145_));
 OAI21_X2 _434_ (.A(net100),
    .B1(net174),
    .B2(_145_),
    .ZN(_146_));
 XOR2_X1 _435_ (.A(_146_),
    .B(net108),
    .Z(\p[15] ));
 AOI21_X2 _436_ (.A(_120_),
    .B1(net102),
    .B2(net120),
    .ZN(_147_));
 AND2_X1 _437_ (.A1(net119),
    .A2(_121_),
    .ZN(_148_));
 INV_X1 _438_ (.A(net105),
    .ZN(_149_));
 OAI21_X2 _439_ (.A(net115),
    .B1(net101),
    .B2(_122_),
    .ZN(_150_));
 AOI21_X4 _440_ (.A(_149_),
    .B1(_150_),
    .B2(_133_),
    .ZN(_151_));
 OAI21_X2 _441_ (.A(_148_),
    .B1(_151_),
    .B2(net106),
    .ZN(_152_));
 NAND2_X2 _442_ (.A1(net116),
    .A2(net105),
    .ZN(_153_));
 NOR2_X2 _443_ (.A1(net112),
    .A2(net107),
    .ZN(_154_));
 NAND3_X2 _444_ (.A1(_154_),
    .A2(_153_),
    .A3(net99),
    .ZN(_155_));
 INV_X1 _445_ (.A(net110),
    .ZN(_156_));
 INV_X1 _446_ (.A(net109),
    .ZN(_157_));
 AOI21_X4 _447_ (.A(_103_),
    .B1(_104_),
    .B2(net113),
    .ZN(_158_));
 OAI21_X4 _448_ (.A(_156_),
    .B1(_158_),
    .B2(_157_),
    .ZN(_159_));
 AOI21_X4 _449_ (.A(_155_),
    .B1(_159_),
    .B2(net111),
    .ZN(_160_));
 OAI21_X4 _450_ (.A(_147_),
    .B1(_152_),
    .B2(_160_),
    .ZN(_161_));
 NOR2_X1 _451_ (.A1(_115_),
    .A2(_114_),
    .ZN(_162_));
 XNOR2_X1 _452_ (.A(net117),
    .B(_162_),
    .ZN(_163_));
 NAND3_X1 _453_ (.A1(net103),
    .A2(_161_),
    .A3(_163_),
    .ZN(_164_));
 AOI21_X1 _454_ (.A(_114_),
    .B1(net104),
    .B2(_115_),
    .ZN(_165_));
 XOR2_X1 _455_ (.A(net117),
    .B(_165_),
    .Z(_166_));
 AND2_X1 _456_ (.A1(net103),
    .A2(_161_),
    .ZN(_167_));
 OAI21_X1 _457_ (.A(_164_),
    .B1(_166_),
    .B2(_167_),
    .ZN(\p[16] ));
 AND2_X4 _460_ (.A1(\ra[8] ),
    .A2(\rb[0] ),
    .ZN(_065_));
 AND2_X2 _462_ (.A1(\rb[0] ),
    .A2(\ra[7] ),
    .ZN(_071_));
 AND2_X1 _464_ (.A1(\rb[0] ),
    .A2(\ra[6] ),
    .ZN(_074_));
 AND2_X1 _466_ (.A1(\rb[0] ),
    .A2(net150),
    .ZN(_077_));
 AND2_X1 _468_ (.A1(net146),
    .A2(net151),
    .ZN(_080_));
 AND2_X1 _470_ (.A1(net146),
    .A2(net152),
    .ZN(_083_));
 AND2_X1 _472_ (.A1(net146),
    .A2(net153),
    .ZN(_086_));
 AND2_X1 _474_ (.A1(net146),
    .A2(net155),
    .ZN(_107_));
 AND2_X1 _476_ (.A1(net146),
    .A2(net156),
    .ZN(\p[0] ));
 AND2_X2 _478_ (.A1(\ra[8] ),
    .A2(net145),
    .ZN(_066_));
 AND2_X1 _479_ (.A1(\ra[7] ),
    .A2(\rb[1] ),
    .ZN(_069_));
 AND2_X2 _480_ (.A1(\ra[6] ),
    .A2(\rb[1] ),
    .ZN(_072_));
 AND2_X1 _481_ (.A1(net150),
    .A2(net144),
    .ZN(_075_));
 AND2_X1 _482_ (.A1(net151),
    .A2(net144),
    .ZN(_078_));
 AND2_X1 _483_ (.A1(net152),
    .A2(net144),
    .ZN(_081_));
 AND2_X1 _484_ (.A1(net153),
    .A2(net144),
    .ZN(_084_));
 AND2_X1 _485_ (.A1(net155),
    .A2(net144),
    .ZN(_087_));
 AND2_X1 _486_ (.A1(net156),
    .A2(net144),
    .ZN(_108_));
 AND2_X1 _488_ (.A1(\ra[8] ),
    .A2(\rb[2] ),
    .ZN(_067_));
 AND2_X1 _489_ (.A1(\ra[7] ),
    .A2(\rb[2] ),
    .ZN(_068_));
 AND2_X4 _490_ (.A1(\ra[6] ),
    .A2(\rb[2] ),
    .ZN(_070_));
 AND2_X1 _491_ (.A1(\ra[5] ),
    .A2(\rb[2] ),
    .ZN(_073_));
 AND2_X1 _492_ (.A1(net151),
    .A2(net143),
    .ZN(_076_));
 AND2_X1 _493_ (.A1(net152),
    .A2(net143),
    .ZN(_079_));
 AND2_X1 _494_ (.A1(net153),
    .A2(net142),
    .ZN(_082_));
 AND2_X1 _495_ (.A1(net155),
    .A2(net142),
    .ZN(_085_));
 AND2_X1 _496_ (.A1(net156),
    .A2(net142),
    .ZN(_088_));
 AND2_X2 _498_ (.A1(net172),
    .A2(net140),
    .ZN(_041_));
 AND2_X1 _499_ (.A1(net147),
    .A2(net140),
    .ZN(_047_));
 AND2_X1 _500_ (.A1(\ra[6] ),
    .A2(net140),
    .ZN(_050_));
 AND2_X2 _501_ (.A1(\ra[5] ),
    .A2(\rb[3] ),
    .ZN(_053_));
 AND2_X1 _502_ (.A1(net151),
    .A2(\rb[3] ),
    .ZN(_056_));
 AND2_X1 _503_ (.A1(net152),
    .A2(net141),
    .ZN(_059_));
 AND2_X1 _504_ (.A1(net153),
    .A2(net141),
    .ZN(_062_));
 AND2_X1 _505_ (.A1(net155),
    .A2(net141),
    .ZN(_105_));
 AND2_X1 _506_ (.A1(net156),
    .A2(net141),
    .ZN(_109_));
 AND2_X2 _508_ (.A1(net172),
    .A2(net137),
    .ZN(_042_));
 XNOR2_X1 _509_ (.A(net102),
    .B(net94),
    .ZN(\p[13] ));
 AND2_X1 _510_ (.A1(net147),
    .A2(net137),
    .ZN(_045_));
 AND2_X1 _511_ (.A1(net148),
    .A2(net137),
    .ZN(_048_));
 AND2_X1 _512_ (.A1(\ra[5] ),
    .A2(\rb[4] ),
    .ZN(_051_));
 AND2_X2 _513_ (.A1(\ra[4] ),
    .A2(\rb[4] ),
    .ZN(_054_));
 AND2_X1 _514_ (.A1(\ra[3] ),
    .A2(net139),
    .ZN(_057_));
 AND2_X1 _515_ (.A1(net154),
    .A2(net139),
    .ZN(_060_));
 AND2_X1 _516_ (.A1(net155),
    .A2(net138),
    .ZN(_063_));
 AND2_X1 _517_ (.A1(net156),
    .A2(net138),
    .ZN(_106_));
 AND2_X1 _519_ (.A1(\ra[8] ),
    .A2(net135),
    .ZN(_043_));
 AOI21_X2 _520_ (.A(net116),
    .B1(net95),
    .B2(net114),
    .ZN(_183_));
 XNOR2_X1 _521_ (.A(net159),
    .B(_183_),
    .ZN(\p[11] ));
 AND2_X1 _522_ (.A1(net147),
    .A2(net135),
    .ZN(_044_));
 AND2_X1 _523_ (.A1(net148),
    .A2(net135),
    .ZN(_046_));
 AND2_X1 _524_ (.A1(net149),
    .A2(net135),
    .ZN(_049_));
 AND2_X1 _525_ (.A1(net157),
    .A2(\rb[5] ),
    .ZN(_052_));
 AND2_X2 _526_ (.A1(\ra[3] ),
    .A2(\rb[5] ),
    .ZN(_055_));
 AND2_X1 _527_ (.A1(net154),
    .A2(net136),
    .ZN(_058_));
 AND2_X1 _528_ (.A1(net155),
    .A2(net136),
    .ZN(_061_));
 AND2_X1 _529_ (.A1(net156),
    .A2(net136),
    .ZN(_064_));
 XOR2_X1 _530_ (.A(net111),
    .B(net175),
    .Z(\p[8] ));
 AND2_X1 _532_ (.A1(\ra[8] ),
    .A2(net133),
    .ZN(_014_));
 AND2_X1 _533_ (.A1(net147),
    .A2(net133),
    .ZN(_021_));
 AND2_X1 _534_ (.A1(net148),
    .A2(net133),
    .ZN(_024_));
 AND2_X1 _535_ (.A1(net149),
    .A2(net133),
    .ZN(_027_));
 AND2_X1 _536_ (.A1(net157),
    .A2(net133),
    .ZN(_030_));
 AND2_X1 _537_ (.A1(\ra[3] ),
    .A2(\rb[6] ),
    .ZN(_033_));
 AND2_X1 _538_ (.A1(\ra[2] ),
    .A2(\rb[6] ),
    .ZN(_036_));
 AND2_X1 _539_ (.A1(net155),
    .A2(net134),
    .ZN(_098_));
 AND2_X1 _540_ (.A1(net156),
    .A2(net134),
    .ZN(_093_));
 AND2_X1 _542_ (.A1(\ra[8] ),
    .A2(net132),
    .ZN(_015_));
 AND2_X1 _543_ (.A1(net147),
    .A2(net132),
    .ZN(_019_));
 AND2_X1 _544_ (.A1(net148),
    .A2(net132),
    .ZN(_022_));
 AND2_X1 _545_ (.A1(net149),
    .A2(net132),
    .ZN(_025_));
 AND2_X1 _546_ (.A1(net157),
    .A2(net132),
    .ZN(_028_));
 AND2_X1 _547_ (.A1(\ra[3] ),
    .A2(net132),
    .ZN(_031_));
 AND2_X1 _548_ (.A1(\ra[2] ),
    .A2(\rb[7] ),
    .ZN(_034_));
 AND2_X2 _549_ (.A1(\ra[1] ),
    .A2(\rb[7] ),
    .ZN(_037_));
 AND2_X1 _550_ (.A1(\ra[0] ),
    .A2(\rb[7] ),
    .ZN(_099_));
 AND2_X1 _552_ (.A1(_010_),
    .A2(net130),
    .ZN(_016_));
 AND2_X1 _553_ (.A1(net130),
    .A2(_002_),
    .ZN(_018_));
 AND2_X1 _554_ (.A1(net130),
    .A2(_003_),
    .ZN(_020_));
 AND2_X1 _555_ (.A1(net130),
    .A2(_004_),
    .ZN(_023_));
 AND2_X1 _556_ (.A1(net130),
    .A2(_005_),
    .ZN(_026_));
 AND2_X1 _557_ (.A1(net130),
    .A2(_006_),
    .ZN(_029_));
 AND2_X1 _558_ (.A1(net130),
    .A2(_007_),
    .ZN(_032_));
 AND2_X1 _559_ (.A1(\rb[8] ),
    .A2(_008_),
    .ZN(_035_));
 AND2_X2 _560_ (.A1(\rb[8] ),
    .A2(_009_),
    .ZN(_038_));
 XOR2_X1 _561_ (.A(net97),
    .B(net168),
    .Z(\p[7] ));
 OR3_X1 _562_ (.A1(_115_),
    .A2(_114_),
    .A3(_096_),
    .ZN(_187_));
 NOR2_X1 _563_ (.A1(_114_),
    .A2(_096_),
    .ZN(_188_));
 NAND2_X1 _564_ (.A1(_125_),
    .A2(_188_),
    .ZN(_189_));
 NOR2_X2 _565_ (.A1(_144_),
    .A2(_145_),
    .ZN(_190_));
 OAI221_X2 _566_ (.A(_187_),
    .B1(_190_),
    .B2(_189_),
    .C1(net117),
    .C2(net118),
    .ZN(_191_));
 XOR2_X1 _567_ (.A(net127),
    .B(_017_),
    .Z(_192_));
 XNOR2_X1 _568_ (.A(_092_),
    .B(_013_),
    .ZN(_193_));
 XNOR2_X1 _569_ (.A(_192_),
    .B(_193_),
    .ZN(_194_));
 XNOR2_X1 _570_ (.A(_102_),
    .B(_089_),
    .ZN(_195_));
 XNOR2_X1 _571_ (.A(_194_),
    .B(_195_),
    .ZN(_196_));
 XOR2_X1 _572_ (.A(net123),
    .B(net126),
    .Z(_197_));
 XNOR2_X1 _573_ (.A(_039_),
    .B(_197_),
    .ZN(_198_));
 XNOR2_X1 _574_ (.A(_196_),
    .B(_198_),
    .ZN(_199_));
 XNOR2_X2 _575_ (.A(_199_),
    .B(_191_),
    .ZN(\p[17] ));
 AOI21_X1 _576_ (.A(net110),
    .B1(net97),
    .B2(net168),
    .ZN(_200_));
 INV_X1 _577_ (.A(_200_),
    .ZN(_201_));
 AOI21_X1 _578_ (.A(net112),
    .B1(net111),
    .B2(_201_),
    .ZN(_202_));
 XNOR2_X1 _579_ (.A(net101),
    .B(_202_),
    .ZN(\p[9] ));
 XOR2_X1 _580_ (.A(net103),
    .B(_161_),
    .Z(\p[14] ));
 NOR2_X1 _581_ (.A1(net106),
    .A2(net96),
    .ZN(_203_));
 NOR2_X2 _582_ (.A1(_160_),
    .A2(_203_),
    .ZN(_204_));
 XOR2_X1 _583_ (.A(_204_),
    .B(net119),
    .Z(\p[12] ));
 AOI21_X1 _584_ (.A(net112),
    .B1(net111),
    .B2(_159_),
    .ZN(_205_));
 INV_X1 _585_ (.A(net101),
    .ZN(_206_));
 OAI21_X2 _586_ (.A(net98),
    .B1(_205_),
    .B2(_206_),
    .ZN(_207_));
 XOR2_X1 _587_ (.A(_207_),
    .B(net114),
    .Z(\p[10] ));
 AND2_X1 _588_ (.A1(net9),
    .A2(net8),
    .ZN(_000_));
 AND2_X1 _589_ (.A1(net18),
    .A2(net17),
    .ZN(_001_));
 FA_X1 _590_ (.A(net126),
    .B(_012_),
    .CI(_235_),
    .CO(_013_),
    .S(_236_));
 FA_X1 _591_ (.A(net126),
    .B(_237_),
    .CI(_238_),
    .CO(_239_),
    .S(_240_));
 FA_X1 _592_ (.A(_011_),
    .B(_241_),
    .CI(_242_),
    .CO(_243_),
    .S(_244_));
 FA_X1 _593_ (.A(_246_),
    .B(_245_),
    .CI(_011_),
    .CO(_247_),
    .S(_248_));
 FA_X1 _594_ (.A(_249_),
    .B(_250_),
    .CI(_251_),
    .CO(_252_),
    .S(_253_));
 FA_X1 _595_ (.A(_254_),
    .B(_256_),
    .CI(_255_),
    .CO(_257_),
    .S(_258_));
 FA_X1 _596_ (.A(_259_),
    .B(_260_),
    .CI(_261_),
    .CO(_262_),
    .S(_263_));
 FA_X1 _597_ (.A(_264_),
    .B(_265_),
    .CI(_266_),
    .CO(_267_),
    .S(_268_));
 FA_X1 _598_ (.A(_269_),
    .B(_271_),
    .CI(_270_),
    .CO(_272_),
    .S(_273_));
 FA_X1 _599_ (.A(_276_),
    .B(_275_),
    .CI(_274_),
    .CO(_277_),
    .S(_278_));
 FA_X1 _600_ (.A(_262_),
    .B(_258_),
    .CI(_279_),
    .CO(_280_),
    .S(_281_));
 FA_X1 _601_ (.A(net131),
    .B(_283_),
    .CI(_282_),
    .CO(_284_),
    .S(_285_));
 FA_X1 _602_ (.A(net128),
    .B(_015_),
    .CI(_016_),
    .CO(_017_),
    .S(_012_));
 FA_X1 _603_ (.A(_014_),
    .B(_015_),
    .CI(_018_),
    .CO(_235_),
    .S(_237_));
 FA_X1 _604_ (.A(_014_),
    .B(_019_),
    .CI(_020_),
    .CO(_238_),
    .S(_241_));
 FA_X1 _605_ (.A(_021_),
    .B(_022_),
    .CI(_023_),
    .CO(_242_),
    .S(_245_));
 FA_X1 _606_ (.A(_024_),
    .B(_025_),
    .CI(_026_),
    .CO(_246_),
    .S(_250_));
 FA_X1 _607_ (.A(_027_),
    .B(_028_),
    .CI(_029_),
    .CO(_251_),
    .S(_255_));
 FA_X1 _608_ (.A(_030_),
    .B(_031_),
    .CI(_032_),
    .CO(_256_),
    .S(_260_));
 FA_X1 _609_ (.A(_033_),
    .B(_034_),
    .CI(_035_),
    .CO(_261_),
    .S(_265_));
 FA_X1 _610_ (.A(_036_),
    .B(_037_),
    .CI(_038_),
    .CO(_266_),
    .S(_270_));
 FA_X1 _611_ (.A(_286_),
    .B(_268_),
    .CI(_272_),
    .CO(_287_),
    .S(_288_));
 FA_X1 _612_ (.A(_267_),
    .B(_263_),
    .CI(_289_),
    .CO(_290_),
    .S(_291_));
 FA_X1 _613_ (.A(_292_),
    .B(_293_),
    .CI(_294_),
    .CO(_039_),
    .S(_040_));
 FA_X1 _614_ (.A(_295_),
    .B(net125),
    .CI(net124),
    .CO(_296_),
    .S(_297_));
 FA_X1 _615_ (.A(_298_),
    .B(_293_),
    .CI(_292_),
    .CO(_299_),
    .S(_300_));
 FA_X1 _616_ (.A(_301_),
    .B(_293_),
    .CI(_292_),
    .CO(_302_),
    .S(_279_));
 FA_X1 _617_ (.A(_304_),
    .B(_303_),
    .CI(_292_),
    .CO(_305_),
    .S(_289_));
 FA_X1 _618_ (.A(_306_),
    .B(_307_),
    .CI(_308_),
    .CO(_309_),
    .S(_286_));
 FA_X1 _619_ (.A(_312_),
    .B(_311_),
    .CI(_310_),
    .CO(_313_),
    .S(_314_));
 FA_X1 _620_ (.A(_316_),
    .B(_317_),
    .CI(_315_),
    .CO(_318_),
    .S(_274_));
 FA_X1 _621_ (.A(_321_),
    .B(_320_),
    .CI(_319_),
    .CO(_322_),
    .S(_323_));
 FA_X1 _622_ (.A(_324_),
    .B(_325_),
    .CI(_326_),
    .CO(_327_),
    .S(_328_));
 FA_X1 _623_ (.A(_040_),
    .B(_240_),
    .CI(_243_),
    .CO(_329_),
    .S(_330_));
 FA_X1 _624_ (.A(_040_),
    .B(_244_),
    .CI(_247_),
    .CO(_331_),
    .S(_332_));
 FA_X1 _625_ (.A(_043_),
    .B(_042_),
    .CI(_041_),
    .CO(_294_),
    .S(_011_));
 FA_X1 _626_ (.A(_041_),
    .B(_042_),
    .CI(_044_),
    .CO(_295_),
    .S(_249_));
 FA_X1 _627_ (.A(_041_),
    .B(_045_),
    .CI(_046_),
    .CO(_298_),
    .S(_254_));
 FA_X1 _628_ (.A(_047_),
    .B(_048_),
    .CI(_049_),
    .CO(_301_),
    .S(_259_));
 FA_X1 _629_ (.A(_050_),
    .B(_051_),
    .CI(_052_),
    .CO(_304_),
    .S(_264_));
 FA_X1 _630_ (.A(_055_),
    .B(_054_),
    .CI(_053_),
    .CO(_308_),
    .S(_269_));
 FA_X1 _631_ (.A(_056_),
    .B(_057_),
    .CI(_058_),
    .CO(_312_),
    .S(_333_));
 FA_X1 _632_ (.A(_061_),
    .B(_060_),
    .CI(_059_),
    .CO(_317_),
    .S(_334_));
 FA_X1 _633_ (.A(_062_),
    .B(_063_),
    .CI(_064_),
    .CO(_321_),
    .S(_335_));
 FA_X1 _634_ (.A(_066_),
    .B(_067_),
    .CI(net129),
    .CO(_293_),
    .S(_292_));
 FA_X1 _635_ (.A(net129),
    .B(_066_),
    .CI(_068_),
    .CO(_303_),
    .S(_306_));
 FA_X1 _636_ (.A(_065_),
    .B(_070_),
    .CI(_069_),
    .CO(_307_),
    .S(_310_));
 FA_X1 _637_ (.A(_071_),
    .B(_072_),
    .CI(_073_),
    .CO(_311_),
    .S(_315_));
 FA_X1 _638_ (.A(_074_),
    .B(_075_),
    .CI(_076_),
    .CO(_316_),
    .S(_319_));
 FA_X1 _639_ (.A(_077_),
    .B(_078_),
    .CI(_079_),
    .CO(_320_),
    .S(_324_));
 FA_X1 _640_ (.A(_080_),
    .B(_081_),
    .CI(_082_),
    .CO(_325_),
    .S(_336_));
 FA_X1 _641_ (.A(_083_),
    .B(_084_),
    .CI(_085_),
    .CO(_337_),
    .S(_338_));
 FA_X1 _642_ (.A(_086_),
    .B(_087_),
    .CI(_088_),
    .CO(_339_),
    .S(_340_));
 FA_X1 _643_ (.A(_314_),
    .B(_341_),
    .CI(_273_),
    .CO(_342_),
    .S(_343_));
 FA_X1 _644_ (.A(_039_),
    .B(_344_),
    .CI(_329_),
    .CO(_089_),
    .S(_345_));
 FA_X1 _645_ (.A(_039_),
    .B(_330_),
    .CI(_331_),
    .CO(_346_),
    .S(_347_));
 FA_X1 _646_ (.A(_296_),
    .B(_332_),
    .CI(_348_),
    .CO(_349_),
    .S(_350_));
 FA_X1 _647_ (.A(_299_),
    .B(_352_),
    .CI(_351_),
    .CO(_353_),
    .S(_354_));
 FA_X1 _648_ (.A(_355_),
    .B(_356_),
    .CI(_090_),
    .CO(_091_),
    .S(\p[6] ));
 FA_X1 _649_ (.A(_257_),
    .B(_253_),
    .CI(_300_),
    .CO(_352_),
    .S(_357_));
 FA_X1 _650_ (.A(net123),
    .B(_236_),
    .CI(_239_),
    .CO(_092_),
    .S(_344_));
 FA_X1 _651_ (.A(_252_),
    .B(_248_),
    .CI(_297_),
    .CO(_348_),
    .S(_351_));
 FA_X1 _652_ (.A(_302_),
    .B(_280_),
    .CI(_357_),
    .CO(_358_),
    .S(_359_));
 FA_X1 _653_ (.A(_305_),
    .B(_290_),
    .CI(_281_),
    .CO(_360_),
    .S(_361_));
 FA_X1 _654_ (.A(_309_),
    .B(_287_),
    .CI(_291_),
    .CO(_362_),
    .S(_363_));
 FA_X1 _655_ (.A(_313_),
    .B(_288_),
    .CI(_342_),
    .CO(_364_),
    .S(_365_));
 FA_X1 _656_ (.A(_318_),
    .B(_277_),
    .CI(_343_),
    .CO(_366_),
    .S(_282_));
 FA_X1 _657_ (.A(_322_),
    .B(_367_),
    .CI(_278_),
    .CO(_283_),
    .S(_368_));
 FA_X1 _658_ (.A(_327_),
    .B(_369_),
    .CI(_370_),
    .CO(_371_),
    .S(_372_));
 FA_X1 _659_ (.A(_373_),
    .B(_374_),
    .CI(_375_),
    .CO(_376_),
    .S(_377_));
 FA_X1 _660_ (.A(_378_),
    .B(_379_),
    .CI(_380_),
    .CO(_381_),
    .S(_382_));
 HA_X1 _661_ (.A(_333_),
    .B(_383_),
    .CO(_341_),
    .S(_275_));
 HA_X1 _662_ (.A(_334_),
    .B(_093_),
    .CO(_276_),
    .S(_384_));
 HA_X1 _663_ (.A(_347_),
    .B(_349_),
    .CO(_385_),
    .S(_386_));
 HA_X1 _664_ (.A(_388_),
    .B(_387_),
    .CO(_094_),
    .S(_095_));
 HA_X1 _665_ (.A(_389_),
    .B(_385_),
    .CO(_096_),
    .S(_097_));
 HA_X1 _666_ (.A(_098_),
    .B(_099_),
    .CO(_271_),
    .S(_383_));
 HA_X1 _667_ (.A(_390_),
    .B(_391_),
    .CO(_100_),
    .S(_101_));
 HA_X1 _668_ (.A(_345_),
    .B(_346_),
    .CO(_102_),
    .S(_389_));
 HA_X1 _669_ (.A(_368_),
    .B(_371_),
    .CO(_392_),
    .S(_393_));
 HA_X1 _670_ (.A(_376_),
    .B(_372_),
    .CO(_394_),
    .S(_355_));
 HA_X1 _671_ (.A(_336_),
    .B(_337_),
    .CO(_373_),
    .S(_395_));
 HA_X1 _672_ (.A(_338_),
    .B(_339_),
    .CO(_378_),
    .S(_396_));
 HA_X1 _673_ (.A(_340_),
    .B(_397_),
    .CO(_398_),
    .S(\p[2] ));
 HA_X1 _674_ (.A(_377_),
    .B(_381_),
    .CO(_356_),
    .S(_399_));
 HA_X1 _675_ (.A(_398_),
    .B(_400_),
    .CO(_401_),
    .S(\p[3] ));
 HA_X1 _676_ (.A(_350_),
    .B(_353_),
    .CO(_402_),
    .S(_403_));
 HA_X1 _677_ (.A(net121),
    .B(net122),
    .CO(_103_),
    .S(_104_));
 HA_X1 _678_ (.A(_105_),
    .B(_106_),
    .CO(_326_),
    .S(_404_));
 HA_X1 _679_ (.A(_107_),
    .B(_108_),
    .CO(_397_),
    .S(\p[1] ));
 HA_X1 _680_ (.A(_359_),
    .B(_360_),
    .CO(_405_),
    .S(_387_));
 HA_X1 _681_ (.A(_365_),
    .B(_366_),
    .CO(_391_),
    .S(_406_));
 HA_X1 _682_ (.A(_399_),
    .B(_407_),
    .CO(_090_),
    .S(\p[5] ));
 HA_X1 _683_ (.A(_109_),
    .B(_396_),
    .CO(_380_),
    .S(_400_));
 HA_X1 _684_ (.A(_285_),
    .B(_392_),
    .CO(_110_),
    .S(_111_));
 HA_X1 _685_ (.A(_382_),
    .B(_401_),
    .CO(_407_),
    .S(\p[4] ));
 HA_X1 _686_ (.A(_393_),
    .B(_394_),
    .CO(_112_),
    .S(_113_));
 HA_X1 _687_ (.A(_386_),
    .B(_402_),
    .CO(_114_),
    .S(_115_));
 HA_X1 _688_ (.A(_335_),
    .B(_328_),
    .CO(_370_),
    .S(_374_));
 HA_X1 _689_ (.A(_354_),
    .B(_358_),
    .CO(_408_),
    .S(_409_));
 HA_X1 _690_ (.A(_410_),
    .B(_411_),
    .CO(_116_),
    .S(_117_));
 HA_X1 _691_ (.A(_403_),
    .B(_408_),
    .CO(_118_),
    .S(_119_));
 HA_X1 _692_ (.A(_323_),
    .B(_384_),
    .CO(_367_),
    .S(_369_));
 HA_X1 _693_ (.A(_405_),
    .B(_409_),
    .CO(_120_),
    .S(_121_));
 HA_X1 _694_ (.A(_404_),
    .B(_395_),
    .CO(_375_),
    .S(_379_));
 HA_X1 _695_ (.A(_406_),
    .B(_284_),
    .CO(_122_),
    .S(_123_));
 HA_X1 _696_ (.A(_361_),
    .B(_362_),
    .CO(_388_),
    .S(_410_));
 HA_X1 _697_ (.A(_363_),
    .B(_364_),
    .CO(_411_),
    .S(_390_));
 CLKBUF_X3 clkbuf_0_clk (.A(clk),
    .Z(clknet_0_clk));
 CLKBUF_X3 clkbuf_2_0__f_clk (.A(clknet_0_clk),
    .Z(clknet_2_0__leaf_clk));
 CLKBUF_X3 clkbuf_2_1__f_clk (.A(clknet_0_clk),
    .Z(clknet_2_1__leaf_clk));
 CLKBUF_X3 clkbuf_2_2__f_clk (.A(clknet_0_clk),
    .Z(clknet_2_2__leaf_clk));
 CLKBUF_X3 clkbuf_2_3__f_clk (.A(clknet_0_clk),
    .Z(clknet_2_3__leaf_clk));
 CLKBUF_X1 clkload0 (.A(clknet_2_1__leaf_clk));
 INV_X2 clkload1 (.A(clknet_2_2__leaf_clk));
 INV_X1 clkload2 (.A(clknet_2_3__leaf_clk));
 BUF_X1 input1 (.A(a[0]),
    .Z(net1));
 BUF_X1 input10 (.A(b[0]),
    .Z(net10));
 BUF_X1 input11 (.A(b[1]),
    .Z(net11));
 BUF_X1 input12 (.A(b[2]),
    .Z(net12));
 BUF_X1 input13 (.A(b[3]),
    .Z(net13));
 BUF_X1 input14 (.A(b[4]),
    .Z(net14));
 BUF_X1 input15 (.A(b[5]),
    .Z(net15));
 BUF_X1 input16 (.A(b[6]),
    .Z(net16));
 BUF_X1 input17 (.A(b[7]),
    .Z(net17));
 BUF_X1 input18 (.A(b_signed),
    .Z(net18));
 BUF_X1 input2 (.A(a[1]),
    .Z(net2));
 BUF_X1 input3 (.A(a[2]),
    .Z(net3));
 BUF_X1 input4 (.A(a[3]),
    .Z(net4));
 BUF_X1 input5 (.A(a[4]),
    .Z(net5));
 BUF_X1 input6 (.A(a[5]),
    .Z(net6));
 BUF_X1 input7 (.A(a[6]),
    .Z(net7));
 BUF_X1 input8 (.A(a[7]),
    .Z(net8));
 BUF_X1 input9 (.A(a_signed),
    .Z(net9));
 BUF_X1 output19 (.A(net19),
    .Z(p_out[0]));
 BUF_X1 output20 (.A(net20),
    .Z(p_out[10]));
 BUF_X1 output21 (.A(net21),
    .Z(p_out[11]));
 BUF_X1 output22 (.A(net22),
    .Z(p_out[12]));
 BUF_X1 output23 (.A(net23),
    .Z(p_out[13]));
 BUF_X1 output24 (.A(net24),
    .Z(p_out[14]));
 BUF_X1 output25 (.A(net25),
    .Z(p_out[15]));
 BUF_X1 output26 (.A(net26),
    .Z(p_out[16]));
 BUF_X1 output27 (.A(net27),
    .Z(p_out[17]));
 BUF_X1 output28 (.A(net28),
    .Z(p_out[1]));
 BUF_X1 output29 (.A(net29),
    .Z(p_out[2]));
 BUF_X1 output30 (.A(net30),
    .Z(p_out[3]));
 BUF_X1 output31 (.A(net31),
    .Z(p_out[4]));
 BUF_X1 output32 (.A(net32),
    .Z(p_out[5]));
 BUF_X1 output33 (.A(net33),
    .Z(p_out[6]));
 BUF_X1 output34 (.A(net34),
    .Z(p_out[7]));
 BUF_X1 output35 (.A(net35),
    .Z(p_out[8]));
 BUF_X1 output36 (.A(net36),
    .Z(p_out[9]));
 DFF_X1 \p_out[0]$_DFF_P_  (.D(\p[0] ),
    .CK(clknet_2_3__leaf_clk),
    .Q(net19),
    .QN(_233_));
 DFF_X1 \p_out[10]$_DFF_P_  (.D(\p[10] ),
    .CK(clknet_2_3__leaf_clk),
    .Q(net20),
    .QN(_223_));
 DFF_X1 \p_out[11]$_DFF_P_  (.D(\p[11] ),
    .CK(clknet_2_3__leaf_clk),
    .Q(net21),
    .QN(_222_));
 DFF_X1 \p_out[12]$_DFF_P_  (.D(\p[12] ),
    .CK(clknet_2_2__leaf_clk),
    .Q(net22),
    .QN(_221_));
 DFF_X1 \p_out[13]$_DFF_P_  (.D(\p[13] ),
    .CK(clknet_2_2__leaf_clk),
    .Q(net23),
    .QN(_220_));
 DFF_X1 \p_out[14]$_DFF_P_  (.D(\p[14] ),
    .CK(clknet_2_2__leaf_clk),
    .Q(net24),
    .QN(_219_));
 DFF_X1 \p_out[15]$_DFF_P_  (.D(\p[15] ),
    .CK(clknet_2_2__leaf_clk),
    .Q(net25),
    .QN(_218_));
 DFF_X1 \p_out[16]$_DFF_P_  (.D(\p[16] ),
    .CK(clknet_2_2__leaf_clk),
    .Q(net26),
    .QN(_217_));
 DFF_X1 \p_out[17]$_DFF_P_  (.D(\p[17] ),
    .CK(clknet_2_2__leaf_clk),
    .Q(net27),
    .QN(_234_));
 DFF_X1 \p_out[1]$_DFF_P_  (.D(\p[1] ),
    .CK(clknet_2_1__leaf_clk),
    .Q(net28),
    .QN(_232_));
 DFF_X1 \p_out[2]$_DFF_P_  (.D(\p[2] ),
    .CK(clknet_2_1__leaf_clk),
    .Q(net29),
    .QN(_231_));
 DFF_X1 \p_out[3]$_DFF_P_  (.D(\p[3] ),
    .CK(clknet_2_1__leaf_clk),
    .Q(net30),
    .QN(_230_));
 DFF_X1 \p_out[4]$_DFF_P_  (.D(\p[4] ),
    .CK(clknet_2_1__leaf_clk),
    .Q(net31),
    .QN(_229_));
 DFF_X1 \p_out[5]$_DFF_P_  (.D(\p[5] ),
    .CK(clknet_2_1__leaf_clk),
    .Q(net32),
    .QN(_228_));
 DFF_X1 \p_out[6]$_DFF_P_  (.D(\p[6] ),
    .CK(clknet_2_3__leaf_clk),
    .Q(net33),
    .QN(_227_));
 DFF_X1 \p_out[7]$_DFF_P_  (.D(\p[7] ),
    .CK(clknet_2_3__leaf_clk),
    .Q(net34),
    .QN(_226_));
 DFF_X1 \p_out[8]$_DFF_P_  (.D(\p[8] ),
    .CK(clknet_2_3__leaf_clk),
    .Q(net35),
    .QN(_225_));
 DFF_X1 \p_out[9]$_DFF_P_  (.D(\p[9] ),
    .CK(clknet_2_3__leaf_clk),
    .Q(net36),
    .QN(_224_));
 BUF_X1 place100 (.A(_125_),
    .Z(net100));
 BUF_X1 place101 (.A(_123_),
    .Z(net101));
 BUF_X1 place102 (.A(_121_),
    .Z(net102));
 BUF_X1 place103 (.A(_119_),
    .Z(net103));
 BUF_X1 place104 (.A(_118_),
    .Z(net104));
 BUF_X2 place105 (.A(_117_),
    .Z(net105));
 BUF_X1 place106 (.A(_116_),
    .Z(net106));
 BUF_X1 place107 (.A(_116_),
    .Z(net107));
 BUF_X1 place108 (.A(_115_),
    .Z(net108));
 BUF_X2 place109 (.A(_113_),
    .Z(net109));
 BUF_X1 place110 (.A(_112_),
    .Z(net110));
 BUF_X2 place111 (.A(_111_),
    .Z(net111));
 BUF_X2 place112 (.A(net158),
    .Z(net112));
 BUF_X1 place113 (.A(_090_),
    .Z(net113));
 BUF_X1 place114 (.A(net115),
    .Z(net114));
 BUF_X1 place115 (.A(_101_),
    .Z(net115));
 BUF_X1 place116 (.A(_100_),
    .Z(net116));
 BUF_X2 place117 (.A(_097_),
    .Z(net117));
 BUF_X1 place118 (.A(_096_),
    .Z(net118));
 BUF_X1 place119 (.A(_095_),
    .Z(net119));
 BUF_X1 place120 (.A(_094_),
    .Z(net120));
 BUF_X1 place121 (.A(_356_),
    .Z(net121));
 BUF_X2 place122 (.A(_355_),
    .Z(net122));
 BUF_X2 place123 (.A(_040_),
    .Z(net123));
 BUF_X1 place124 (.A(_292_),
    .Z(net124));
 BUF_X1 place125 (.A(_293_),
    .Z(net125));
 BUF_X4 place126 (.A(_011_),
    .Z(net126));
 BUF_X1 place127 (.A(_012_),
    .Z(net127));
 BUF_X1 place128 (.A(_014_),
    .Z(net128));
 BUF_X4 place129 (.A(_065_),
    .Z(net129));
 BUF_X2 place130 (.A(\rb[8] ),
    .Z(net130));
 BUF_X1 place131 (.A(\rb[8] ),
    .Z(net131));
 BUF_X2 place132 (.A(\rb[7] ),
    .Z(net132));
 BUF_X1 place133 (.A(\rb[6] ),
    .Z(net133));
 BUF_X1 place134 (.A(\rb[6] ),
    .Z(net134));
 BUF_X1 place135 (.A(\rb[5] ),
    .Z(net135));
 BUF_X2 place136 (.A(\rb[5] ),
    .Z(net136));
 BUF_X1 place137 (.A(\rb[4] ),
    .Z(net137));
 BUF_X1 place138 (.A(net139),
    .Z(net138));
 BUF_X2 place139 (.A(\rb[4] ),
    .Z(net139));
 BUF_X2 place140 (.A(\rb[3] ),
    .Z(net140));
 BUF_X1 place141 (.A(\rb[3] ),
    .Z(net141));
 BUF_X1 place142 (.A(net143),
    .Z(net142));
 BUF_X1 place143 (.A(\rb[2] ),
    .Z(net143));
 BUF_X2 place144 (.A(\rb[1] ),
    .Z(net144));
 BUF_X1 place145 (.A(\rb[1] ),
    .Z(net145));
 BUF_X1 place146 (.A(\rb[0] ),
    .Z(net146));
 BUF_X1 place147 (.A(\ra[7] ),
    .Z(net147));
 BUF_X1 place148 (.A(\ra[6] ),
    .Z(net148));
 BUF_X1 place149 (.A(\ra[5] ),
    .Z(net149));
 BUF_X1 place150 (.A(\ra[5] ),
    .Z(net150));
 BUF_X2 place151 (.A(\ra[4] ),
    .Z(net151));
 BUF_X1 place152 (.A(\ra[3] ),
    .Z(net152));
 BUF_X1 place153 (.A(net154),
    .Z(net153));
 BUF_X1 place154 (.A(\ra[2] ),
    .Z(net154));
 BUF_X2 place155 (.A(\ra[1] ),
    .Z(net155));
 BUF_X2 place156 (.A(\ra[0] ),
    .Z(net156));
 BUF_X1 place94 (.A(net174),
    .Z(net94));
 BUF_X1 place95 (.A(_143_),
    .Z(net95));
 BUF_X2 place96 (.A(_151_),
    .Z(net96));
 BUF_X1 place97 (.A(_091_),
    .Z(net97));
 BUF_X1 place98 (.A(net99),
    .Z(net98));
 BUF_X1 place99 (.A(_136_),
    .Z(net99));
 DFF_X1 \ra[0]$_DFF_P_  (.D(net1),
    .CK(clknet_2_1__leaf_clk),
    .Q(\ra[0] ),
    .QN(_009_));
 DFF_X1 \ra[1]$_DFF_P_  (.D(net2),
    .CK(clknet_2_1__leaf_clk),
    .Q(\ra[1] ),
    .QN(_008_));
 DFF_X1 \ra[2]$_DFF_P_  (.D(net3),
    .CK(clknet_2_0__leaf_clk),
    .Q(\ra[2] ),
    .QN(_007_));
 DFF_X1 \ra[3]$_DFF_P_  (.D(net4),
    .CK(clknet_2_0__leaf_clk),
    .Q(\ra[3] ),
    .QN(_006_));
 DFF_X1 \ra[4]$_DFF_P_  (.D(net5),
    .CK(clknet_2_0__leaf_clk),
    .Q(\ra[4] ),
    .QN(_005_));
 DFF_X1 \ra[5]$_DFF_P_  (.D(net6),
    .CK(clknet_2_0__leaf_clk),
    .Q(\ra[5] ),
    .QN(_004_));
 DFF_X1 \ra[6]$_DFF_P_  (.D(net7),
    .CK(clknet_2_0__leaf_clk),
    .Q(\ra[6] ),
    .QN(_003_));
 DFF_X1 \ra[7]$_DFF_P_  (.D(net8),
    .CK(clknet_2_0__leaf_clk),
    .Q(\ra[7] ),
    .QN(_002_));
 DFF_X1 \ra[8]$_DFF_P_  (.D(_000_),
    .CK(clknet_2_0__leaf_clk),
    .Q(\ra[8] ),
    .QN(_010_));
 DFF_X1 \rb[0]$_DFF_P_  (.D(net10),
    .CK(clknet_2_1__leaf_clk),
    .Q(\rb[0] ),
    .QN(_216_));
 DFF_X1 \rb[1]$_DFF_P_  (.D(net11),
    .CK(clknet_2_1__leaf_clk),
    .Q(\rb[1] ),
    .QN(_215_));
 DFF_X1 \rb[2]$_DFF_P_  (.D(net12),
    .CK(clknet_2_1__leaf_clk),
    .Q(\rb[2] ),
    .QN(_214_));
 DFF_X1 \rb[3]$_DFF_P_  (.D(net13),
    .CK(clknet_2_0__leaf_clk),
    .Q(\rb[3] ),
    .QN(_213_));
 DFF_X1 \rb[4]$_DFF_P_  (.D(net14),
    .CK(clknet_2_0__leaf_clk),
    .Q(\rb[4] ),
    .QN(_212_));
 DFF_X1 \rb[5]$_DFF_P_  (.D(net15),
    .CK(clknet_2_0__leaf_clk),
    .Q(\rb[5] ),
    .QN(_211_));
 DFF_X1 \rb[6]$_DFF_P_  (.D(net16),
    .CK(clknet_2_0__leaf_clk),
    .Q(\rb[6] ),
    .QN(_210_));
 DFF_X1 \rb[7]$_DFF_P_  (.D(net17),
    .CK(clknet_2_3__leaf_clk),
    .Q(\rb[7] ),
    .QN(_209_));
 DFF_X1 \rb[8]$_DFF_P_  (.D(_001_),
    .CK(clknet_2_3__leaf_clk),
    .Q(\rb[8] ),
    .QN(_208_));
 BUF_X1 rebuffer157 (.A(\ra[4] ),
    .Z(net157));
 BUF_X2 rebuffer158 (.A(_110_),
    .Z(net158));
 BUF_X1 rebuffer159 (.A(net105),
    .Z(net159));
 BUF_X1 rebuffer168 (.A(net109),
    .Z(net168));
 BUF_X1 rebuffer172 (.A(\ra[8] ),
    .Z(net172));
 BUF_X2 rebuffer174 (.A(_144_),
    .Z(net174));
 BUF_X1 rebuffer175 (.A(_159_),
    .Z(net175));
endmodule
