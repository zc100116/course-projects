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

 wire net_7;
 wire net_6;
 wire net_5;
 wire net_4;
 wire net_3;
 wire net_2;
 wire net_1;
 wire \p[0] ;
 wire \p[1] ;
 wire \p[2] ;
 wire \p[3] ;
 wire \p[4] ;
 wire \p[5] ;
 wire \p[6] ;
 wire \p[7] ;
 wire \p[8] ;
 wire \p[9] ;
 wire \p[10] ;
 wire \p[11] ;
 wire \p[12] ;
 wire \p[13] ;
 wire \p[14] ;
 wire \p[15] ;
 wire \p[16] ;
 wire \p[17] ;
 wire _227_;
 wire _236_;
 wire _237_;
 wire _238_;
 wire _239_;
 wire _240_;
 wire _241_;
 wire _242_;
 wire _243_;
 wire _244_;
 wire _228_;
 wire _229_;
 wire _230_;
 wire _231_;
 wire _232_;
 wire _233_;
 wire _234_;
 wire _235_;
 wire _245_;
 wire _254_;
 wire _255_;
 wire _256_;
 wire _257_;
 wire _258_;
 wire _259_;
 wire _260_;
 wire _261_;
 wire _262_;
 wire _246_;
 wire _247_;
 wire _248_;
 wire _249_;
 wire _250_;
 wire _251_;
 wire _252_;
 wire _253_;
 wire _204_;
 wire _210_;
 wire _212_;
 wire _197_;
 wire _138_;
 wire _220_;
 wire _224_;
 wire _218_;
 wire _214_;
 wire _195_;
 wire _207_;
 wire _222_;
 wire _216_;
 wire _361_;
 wire _209_;
 wire _202_;
 wire _194_;
 wire _205_;
 wire _211_;
 wire _213_;
 wire _198_;
 wire _139_;
 wire _221_;
 wire _225_;
 wire _219_;
 wire _215_;
 wire _196_;
 wire _208_;
 wire _223_;
 wire _217_;
 wire _368_;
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
 wire _124_;
 wire _125_;
 wire _126_;
 wire _127_;
 wire _128_;
 wire _129_;
 wire _130_;
 wire _131_;
 wire _132_;
 wire _133_;
 wire _134_;
 wire _135_;
 wire _136_;
 wire _137_;
 wire _140_;
 wire _141_;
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
 wire _168_;
 wire _169_;
 wire _170_;
 wire _171_;
 wire _172_;
 wire _173_;
 wire _174_;
 wire _175_;
 wire _176_;
 wire _177_;
 wire _178_;
 wire _179_;
 wire _180_;
 wire _181_;
 wire _182_;
 wire _183_;
 wire _184_;
 wire _185_;
 wire _186_;
 wire _187_;
 wire _188_;
 wire _189_;
 wire _190_;
 wire _191_;
 wire _192_;
 wire _193_;
 wire _199_;
 wire _200_;
 wire _201_;
 wire _203_;
 wire _206_;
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
 wire _362_;
 wire _363_;
 wire _364_;
 wire _365_;
 wire _366_;
 wire _367_;
 wire _369_;
 wire _370_;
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
 wire net37;
 wire net38;
 wire net39;
 wire net40;
 wire net41;
 wire net42;
 wire net43;
 wire clknet_2_0__leaf_clk;
 wire net150;
 wire net146;
 wire net147;
 wire net148;
 wire net149;
 wire net152;
 wire net151;
 wire net153;
 wire net154;
 wire net159;
 wire net155;
 wire net156;
 wire net157;
 wire net158;
 wire net160;
 wire net161;
 wire net162;
 wire net163;
 wire net164;
 wire net165;
 wire net166;
 wire net167;
 wire clknet_0_clk;
 wire clknet_2_1__leaf_clk;
 wire clknet_2_2__leaf_clk;
 wire clknet_2_3__leaf_clk;
 wire net221;
 wire net222;

 FA_X1 _371_ (.A(_348_),
    .B(_349_),
    .CI(_350_),
    .CO(_036_),
    .S(_037_));
 FA_X1 _372_ (.A(_337_),
    .B(_338_),
    .CI(_339_),
    .CO(_038_),
    .S(_039_));
 FA_X1 _373_ (.A(_330_),
    .B(_331_),
    .CI(_332_),
    .CO(_040_),
    .S(_041_));
 FA_X1 _374_ (.A(_322_),
    .B(_323_),
    .CI(_324_),
    .CO(_042_),
    .S(_043_));
 FA_X1 _375_ (.A(_044_),
    .B(_046_),
    .CI(_045_),
    .CO(_047_),
    .S(_048_));
 FA_X1 _376_ (.A(_051_),
    .B(_050_),
    .CI(_049_),
    .CO(_052_),
    .S(_053_));
 FA_X1 _377_ (.A(_056_),
    .B(_055_),
    .CI(_054_),
    .CO(_057_),
    .S(_058_));
 FA_X1 _378_ (.A(_059_),
    .B(_061_),
    .CI(_060_),
    .CO(_062_),
    .S(_063_));
 FA_X1 _379_ (.A(_066_),
    .B(_065_),
    .CI(_064_),
    .CO(_067_),
    .S(_054_));
 FA_X1 _380_ (.A(_064_),
    .B(_065_),
    .CI(_068_),
    .CO(_069_),
    .S(_070_));
 FA_X1 _381_ (.A(_071_),
    .B(_065_),
    .CI(_064_),
    .CO(_072_),
    .S(_073_));
 FA_X1 _382_ (.A(_074_),
    .B(_065_),
    .CI(_064_),
    .CO(_075_),
    .S(_049_));
 FA_X1 _383_ (.A(_077_),
    .B(_076_),
    .CI(_064_),
    .CO(_078_),
    .S(_079_));
 FA_X1 _384_ (.A(_080_),
    .B(_081_),
    .CI(_082_),
    .CO(_083_),
    .S(_084_));
 FA_X1 _385_ (.A(_087_),
    .B(_086_),
    .CI(_085_),
    .CO(_088_),
    .S(_089_));
 FA_X1 _386_ (.A(_092_),
    .B(_091_),
    .CI(_090_),
    .CO(_059_),
    .S(_093_));
 FA_X1 _387_ (.A(_096_),
    .B(_095_),
    .CI(_094_),
    .CO(_097_),
    .S(_098_));
 FA_X1 _388_ (.A(_101_),
    .B(_100_),
    .CI(_099_),
    .CO(_102_),
    .S(_103_));
 FA_X1 _389_ (.A(_097_),
    .B(_105_),
    .CI(_104_),
    .CO(_106_),
    .S(_107_));
 FA_X1 _390_ (.A(_036_),
    .B(_109_),
    .CI(_108_),
    .CO(_110_),
    .S(_111_));
 FA_X1 _391_ (.A(_112_),
    .B(_037_),
    .CI(_113_),
    .CO(_114_),
    .S(_115_));
 FA_X1 _392_ (.A(_116_),
    .B(_117_),
    .CI(_038_),
    .CO(_118_),
    .S(_050_));
 FA_X1 _393_ (.A(_078_),
    .B(_119_),
    .CI(_053_),
    .CO(_120_),
    .S(_121_));
 FA_X1 _394_ (.A(_088_),
    .B(_123_),
    .CI(_122_),
    .CO(_124_),
    .S(_125_));
 FA_X1 _395_ (.A(_126_),
    .B(_039_),
    .CI(_040_),
    .CO(_051_),
    .S(_127_));
 FA_X1 _396_ (.A(_128_),
    .B(_041_),
    .CI(_042_),
    .CO(_129_),
    .S(_130_));
 FA_X1 _397_ (.A(_131_),
    .B(_132_),
    .CI(_043_),
    .CO(_133_),
    .S(_134_));
 FA_X1 _398_ (.A(_340_),
    .B(_351_),
    .CI(_346_),
    .CO(_066_),
    .S(_108_));
 FA_X1 _399_ (.A(_340_),
    .B(_346_),
    .CI(_347_),
    .CO(_068_),
    .S(_112_));
 FA_X1 _400_ (.A(_340_),
    .B(_341_),
    .CI(_342_),
    .CO(_071_),
    .S(_116_));
 FA_X1 _401_ (.A(_334_),
    .B(_335_),
    .CI(_336_),
    .CO(_074_),
    .S(_126_));
 FA_X1 _402_ (.A(_327_),
    .B(_328_),
    .CI(_329_),
    .CO(_077_),
    .S(_128_));
 FA_X1 _403_ (.A(_319_),
    .B(_320_),
    .CI(_321_),
    .CO(_082_),
    .S(_131_));
 FA_X1 _404_ (.A(_311_),
    .B(_312_),
    .CI(_313_),
    .CO(_087_),
    .S(_135_));
 FA_X1 _405_ (.A(_304_),
    .B(_305_),
    .CI(_306_),
    .CO(_092_),
    .S(_136_));
 FA_X1 _406_ (.A(_295_),
    .B(_296_),
    .CI(_297_),
    .CO(_096_),
    .S(_137_));
 FA_X1 _407_ (.A(net150),
    .B(_106_),
    .CI(_063_),
    .CO(_138_),
    .S(_139_));
 FA_X1 _408_ (.A(_069_),
    .B(_141_),
    .CI(_140_),
    .CO(_142_),
    .S(_143_));
 FA_X1 _409_ (.A(_144_),
    .B(_145_),
    .CI(_146_),
    .CO(_147_),
    .S(_148_));
 FA_X1 _410_ (.A(_067_),
    .B(_149_),
    .CI(_058_),
    .CO(_150_),
    .S(_151_));
 FA_X1 _411_ (.A(_333_),
    .B(_325_),
    .CI(_316_),
    .CO(_065_),
    .S(_064_));
 FA_X1 _412_ (.A(_316_),
    .B(_326_),
    .CI(_325_),
    .CO(_076_),
    .S(_080_));
 FA_X1 _413_ (.A(_318_),
    .B(_317_),
    .CI(_316_),
    .CO(_081_),
    .S(_085_));
 FA_X1 _414_ (.A(_308_),
    .B(_309_),
    .CI(_310_),
    .CO(_086_),
    .S(_090_));
 FA_X1 _415_ (.A(_301_),
    .B(_303_),
    .CI(_302_),
    .CO(_091_),
    .S(_094_));
 FA_X1 _416_ (.A(_298_),
    .B(_299_),
    .CI(_300_),
    .CO(_095_),
    .S(_099_));
 FA_X1 _417_ (.A(_292_),
    .B(_293_),
    .CI(_294_),
    .CO(_100_),
    .S(_152_));
 FA_X1 _418_ (.A(_286_),
    .B(_287_),
    .CI(_288_),
    .CO(_153_),
    .S(_154_));
 FA_X1 _419_ (.A(_283_),
    .B(_284_),
    .CI(_285_),
    .CO(_155_),
    .S(_156_));
 FA_X1 _420_ (.A(_072_),
    .B(_158_),
    .CI(_157_),
    .CO(_159_),
    .S(_160_));
 FA_X1 _421_ (.A(_133_),
    .B(_130_),
    .CI(_084_),
    .CO(_161_),
    .S(_122_));
 FA_X1 _422_ (.A(_129_),
    .B(_127_),
    .CI(_079_),
    .CO(_119_),
    .S(_162_));
 FA_X1 _423_ (.A(_067_),
    .B(_163_),
    .CI(_057_),
    .CO(_164_),
    .S(_165_));
 FA_X1 _424_ (.A(_102_),
    .B(_167_),
    .CI(_166_),
    .CO(_168_),
    .S(_169_));
 FA_X1 _425_ (.A(_075_),
    .B(_052_),
    .CI(_170_),
    .CO(_171_),
    .S(_172_));
 FA_X1 _426_ (.A(_134_),
    .B(_173_),
    .CI(_089_),
    .CO(_123_),
    .S(_060_));
 FA_X1 _427_ (.A(_070_),
    .B(_111_),
    .CI(_114_),
    .CO(_141_),
    .S(_157_));
 FA_X1 _428_ (.A(_054_),
    .B(_174_),
    .CI(_175_),
    .CO(_176_),
    .S(_163_));
 FA_X1 _429_ (.A(_083_),
    .B(_161_),
    .CI(_162_),
    .CO(_177_),
    .S(_178_));
 FA_X1 _430_ (.A(_093_),
    .B(_179_),
    .CI(_180_),
    .CO(_061_),
    .S(_104_));
 FA_X1 _431_ (.A(_073_),
    .B(_115_),
    .CI(_118_),
    .CO(_158_),
    .S(_170_));
 FA_X1 _432_ (.A(_355_),
    .B(_358_),
    .CI(_360_),
    .CO(_181_),
    .S(_182_));
 FA_X1 _433_ (.A(_355_),
    .B(_358_),
    .CI(_359_),
    .CO(_183_),
    .S(_184_));
 FA_X1 _434_ (.A(_355_),
    .B(_356_),
    .CI(_357_),
    .CO(_185_),
    .S(_186_));
 FA_X1 _435_ (.A(_352_),
    .B(_353_),
    .CI(_354_),
    .CO(_187_),
    .S(_109_));
 FA_X1 _436_ (.A(_110_),
    .B(_188_),
    .CI(_054_),
    .CO(_149_),
    .S(_140_));
 FA_X1 _437_ (.A(net148),
    .B(_182_),
    .CI(_183_),
    .CO(_189_),
    .S(_174_));
 FA_X1 _438_ (.A(_108_),
    .B(_184_),
    .CI(_185_),
    .CO(_175_),
    .S(_055_));
 FA_X1 _439_ (.A(_108_),
    .B(_186_),
    .CI(_187_),
    .CO(_056_),
    .S(_188_));
 FA_X1 _440_ (.A(_343_),
    .B(_344_),
    .CI(_345_),
    .CO(_113_),
    .S(_117_));
 HA_X1 _441_ (.A(_314_),
    .B(_315_),
    .CO(_132_),
    .S(_190_));
 HA_X1 _442_ (.A(_191_),
    .B(_192_),
    .CO(_193_),
    .S(_194_));
 HA_X1 _443_ (.A(_160_),
    .B(_171_),
    .CO(_195_),
    .S(_196_));
 HA_X1 _444_ (.A(_107_),
    .B(_168_),
    .CO(_197_),
    .S(_198_));
 HA_X1 _445_ (.A(_152_),
    .B(_153_),
    .CO(_044_),
    .S(_199_));
 HA_X1 _446_ (.A(_154_),
    .B(_155_),
    .CO(_144_),
    .S(_200_));
 HA_X1 _447_ (.A(_156_),
    .B(_201_),
    .CO(_191_),
    .S(_202_));
 HA_X1 _448_ (.A(_098_),
    .B(_203_),
    .CO(_105_),
    .S(_166_));
 HA_X1 _449_ (.A(_148_),
    .B(_193_),
    .CO(_204_),
    .S(_205_));
 HA_X1 _450_ (.A(_206_),
    .B(_199_),
    .CO(_046_),
    .S(_145_));
 HA_X1 _451_ (.A(_290_),
    .B(_291_),
    .CO(_101_),
    .S(_206_));
 HA_X1 _452_ (.A(_135_),
    .B(_190_),
    .CO(_173_),
    .S(_179_));
 HA_X1 _453_ (.A(_136_),
    .B(_307_),
    .CO(_180_),
    .S(_203_));
 HA_X1 _454_ (.A(_289_),
    .B(_200_),
    .CO(_146_),
    .S(_192_));
 HA_X1 _455_ (.A(_143_),
    .B(_159_),
    .CO(_207_),
    .S(_208_));
 HA_X1 _456_ (.A(_281_),
    .B(_282_),
    .CO(_201_),
    .S(_209_));
 HA_X1 _457_ (.A(_048_),
    .B(_147_),
    .CO(_210_),
    .S(_211_));
 HA_X1 _458_ (.A(_169_),
    .B(_047_),
    .CO(_212_),
    .S(_213_));
 HA_X1 _459_ (.A(_172_),
    .B(_120_),
    .CO(_214_),
    .S(_215_));
 HA_X1 _460_ (.A(_165_),
    .B(_150_),
    .CO(_216_),
    .S(_217_));
 HA_X1 _461_ (.A(_121_),
    .B(_177_),
    .CO(_218_),
    .S(_219_));
 HA_X1 _462_ (.A(_125_),
    .B(_062_),
    .CO(_220_),
    .S(_221_));
 HA_X1 _463_ (.A(_151_),
    .B(_142_),
    .CO(_222_),
    .S(_223_));
 HA_X1 _464_ (.A(_178_),
    .B(_124_),
    .CO(_224_),
    .S(_225_));
 HA_X1 _465_ (.A(_103_),
    .B(_137_),
    .CO(_167_),
    .S(_045_));
 ALU_18_0_18_0_18_KOGGE_STONE _467_ (.A({_368_,
    _217_,
    _223_,
    _208_,
    _196_,
    _215_,
    _219_,
    _225_,
    _221_,
    _139_,
    _198_,
    _213_,
    _211_,
    _205_,
    _194_,
    _202_,
    _209_,
    _361_}),
    .B({_216_,
    _222_,
    _207_,
    _195_,
    _214_,
    _218_,
    _224_,
    _220_,
    _138_,
    _197_,
    _212_,
    _210_,
    _204_,
    net_6,
    net_5,
    net_4,
    net_3,
    net_2}),
    .BI(net_1),
    .CI(net_7),
    .CO({_253_,
    _252_,
    _251_,
    _250_,
    _249_,
    _248_,
    _247_,
    _246_,
    _262_,
    _261_,
    _260_,
    _259_,
    _258_,
    _257_,
    _256_,
    _255_,
    _254_,
    _245_}),
    .X({_235_,
    _234_,
    _233_,
    _232_,
    _231_,
    _230_,
    _229_,
    _228_,
    _244_,
    _243_,
    _242_,
    _241_,
    _240_,
    _239_,
    _238_,
    _237_,
    _236_,
    _227_}),
    .Y({\p[17] ,
    \p[16] ,
    \p[15] ,
    \p[14] ,
    \p[13] ,
    \p[12] ,
    \p[11] ,
    \p[10] ,
    \p[9] ,
    \p[8] ,
    \p[7] ,
    \p[6] ,
    \p[5] ,
    \p[4] ,
    \p[3] ,
    \p[2] ,
    \p[1] ,
    \p[0] }));
 LOGIC0_X1 _467__1 (.Z(net_1));
 LOGIC0_X1 _467__2 (.Z(net_2));
 LOGIC0_X1 _467__3 (.Z(net_3));
 LOGIC0_X1 _467__4 (.Z(net_4));
 LOGIC0_X1 _467__5 (.Z(net_5));
 LOGIC0_X1 _467__6 (.Z(net_6));
 LOGIC0_X1 _467__7 (.Z(net_7));
 AND2_X1 _468_ (.A1(net166),
    .A2(net158),
    .ZN(_281_));
 AND2_X1 _469_ (.A1(net167),
    .A2(net157),
    .ZN(_282_));
 AND2_X1 _470_ (.A1(net165),
    .A2(net158),
    .ZN(_283_));
 AND2_X1 _471_ (.A1(net166),
    .A2(net157),
    .ZN(_284_));
 AND2_X1 _472_ (.A1(net167),
    .A2(net156),
    .ZN(_285_));
 AND2_X1 _473_ (.A1(net163),
    .A2(net158),
    .ZN(_286_));
 AND2_X1 _474_ (.A1(net165),
    .A2(net157),
    .ZN(_287_));
 AND2_X1 _475_ (.A1(net166),
    .A2(net156),
    .ZN(_288_));
 AND2_X1 _476_ (.A1(net167),
    .A2(net155),
    .ZN(_289_));
 AND2_X1 _477_ (.A1(net166),
    .A2(net155),
    .ZN(_290_));
 AND2_X1 _478_ (.A1(net167),
    .A2(net154),
    .ZN(_291_));
 AND2_X1 _479_ (.A1(net162),
    .A2(net159),
    .ZN(_292_));
 AND2_X1 _480_ (.A1(net163),
    .A2(net157),
    .ZN(_293_));
 AND2_X1 _481_ (.A1(net165),
    .A2(net156),
    .ZN(_294_));
 AND2_X1 _482_ (.A1(net165),
    .A2(net155),
    .ZN(_295_));
 AND2_X1 _483_ (.A1(net166),
    .A2(net154),
    .ZN(_296_));
 AND2_X1 _484_ (.A1(net167),
    .A2(net153),
    .ZN(_297_));
 AND2_X1 _485_ (.A1(net161),
    .A2(net159),
    .ZN(_298_));
 AND2_X4 _486_ (.A1(net162),
    .A2(net157),
    .ZN(_299_));
 AND2_X2 _487_ (.A1(net163),
    .A2(net156),
    .ZN(_300_));
 AND2_X1 _488_ (.A1(net160),
    .A2(net159),
    .ZN(_301_));
 AND2_X1 _489_ (.A1(net161),
    .A2(net157),
    .ZN(_302_));
 AND2_X1 _490_ (.A1(net162),
    .A2(net156),
    .ZN(_303_));
 AND2_X1 _491_ (.A1(net164),
    .A2(net155),
    .ZN(_304_));
 AND2_X1 _492_ (.A1(net165),
    .A2(net154),
    .ZN(_305_));
 AND2_X1 _493_ (.A1(net166),
    .A2(net153),
    .ZN(_306_));
 AND2_X1 _494_ (.A1(net167),
    .A2(net152),
    .ZN(_307_));
 AND2_X1 _495_ (.A1(_273_),
    .A2(_272_),
    .ZN(_308_));
 AND2_X2 _496_ (.A1(_274_),
    .A2(_271_),
    .ZN(_309_));
 AND2_X1 _497_ (.A1(_275_),
    .A2(_270_),
    .ZN(_310_));
 AND2_X1 _498_ (.A1(net162),
    .A2(net155),
    .ZN(_311_));
 AND2_X1 _499_ (.A1(net164),
    .A2(net154),
    .ZN(_312_));
 AND2_X1 _500_ (.A1(net165),
    .A2(net153),
    .ZN(_313_));
 AND2_X1 _501_ (.A1(net166),
    .A2(net152),
    .ZN(_314_));
 AND2_X1 _502_ (.A1(_280_),
    .A2(_265_),
    .ZN(_315_));
 AND2_X4 _503_ (.A1(_272_),
    .A2(_263_),
    .ZN(_316_));
 AND2_X2 _504_ (.A1(_273_),
    .A2(_271_),
    .ZN(_317_));
 AND2_X1 _505_ (.A1(_274_),
    .A2(_270_),
    .ZN(_318_));
 AND2_X1 _506_ (.A1(_275_),
    .A2(_269_),
    .ZN(_319_));
 AND2_X1 _507_ (.A1(_276_),
    .A2(_268_),
    .ZN(_320_));
 AND2_X1 _508_ (.A1(_277_),
    .A2(_267_),
    .ZN(_321_));
 AND2_X1 _509_ (.A1(_278_),
    .A2(_266_),
    .ZN(_322_));
 AND2_X1 _510_ (.A1(_279_),
    .A2(_265_),
    .ZN(_323_));
 AND2_X1 _511_ (.A1(_016_),
    .A2(_264_),
    .ZN(_324_));
 AND2_X4 _512_ (.A1(_271_),
    .A2(_263_),
    .ZN(_325_));
 AND2_X1 _513_ (.A1(_273_),
    .A2(_270_),
    .ZN(_326_));
 AND2_X1 _514_ (.A1(_274_),
    .A2(_269_),
    .ZN(_327_));
 AND2_X1 _515_ (.A1(_275_),
    .A2(_268_),
    .ZN(_328_));
 AND2_X1 _516_ (.A1(_276_),
    .A2(_267_),
    .ZN(_329_));
 AND2_X1 _517_ (.A1(_277_),
    .A2(_266_),
    .ZN(_330_));
 AND2_X1 _518_ (.A1(_278_),
    .A2(_265_),
    .ZN(_331_));
 AND2_X1 _519_ (.A1(_015_),
    .A2(_264_),
    .ZN(_332_));
 AND2_X2 _520_ (.A1(_270_),
    .A2(_263_),
    .ZN(_333_));
 AND2_X1 _521_ (.A1(_273_),
    .A2(_269_),
    .ZN(_334_));
 AND2_X1 _522_ (.A1(_274_),
    .A2(net222),
    .ZN(_335_));
 AND2_X1 _523_ (.A1(_275_),
    .A2(_267_),
    .ZN(_336_));
 AND2_X1 _524_ (.A1(_276_),
    .A2(_266_),
    .ZN(_337_));
 AND2_X1 _525_ (.A1(_277_),
    .A2(_265_),
    .ZN(_338_));
 AND2_X1 _526_ (.A1(_014_),
    .A2(_264_),
    .ZN(_339_));
 AND2_X4 _527_ (.A1(_269_),
    .A2(_263_),
    .ZN(_340_));
 AND2_X1 _528_ (.A1(_273_),
    .A2(net222),
    .ZN(_341_));
 AND2_X1 _529_ (.A1(_274_),
    .A2(_267_),
    .ZN(_342_));
 AND2_X1 _530_ (.A1(_275_),
    .A2(_266_),
    .ZN(_343_));
 AND2_X1 _531_ (.A1(_276_),
    .A2(_265_),
    .ZN(_344_));
 AND2_X1 _532_ (.A1(_013_),
    .A2(_264_),
    .ZN(_345_));
 AND2_X4 _533_ (.A1(net221),
    .A2(_263_),
    .ZN(_346_));
 AND2_X1 _534_ (.A1(_273_),
    .A2(_267_),
    .ZN(_347_));
 AND2_X1 _535_ (.A1(_274_),
    .A2(_266_),
    .ZN(_348_));
 AND2_X1 _536_ (.A1(_275_),
    .A2(_265_),
    .ZN(_349_));
 AND2_X1 _537_ (.A1(_012_),
    .A2(net149),
    .ZN(_350_));
 AND2_X2 _538_ (.A1(_267_),
    .A2(_263_),
    .ZN(_351_));
 AND2_X1 _539_ (.A1(_273_),
    .A2(_266_),
    .ZN(_352_));
 AND2_X1 _540_ (.A1(_274_),
    .A2(net151),
    .ZN(_353_));
 AND2_X1 _541_ (.A1(_011_),
    .A2(net149),
    .ZN(_354_));
 AND2_X1 _542_ (.A1(_266_),
    .A2(_263_),
    .ZN(_355_));
 AND2_X1 _543_ (.A1(_273_),
    .A2(net151),
    .ZN(_356_));
 AND2_X1 _544_ (.A1(_010_),
    .A2(net149),
    .ZN(_357_));
 AND2_X1 _545_ (.A1(net151),
    .A2(_263_),
    .ZN(_358_));
 AND2_X1 _546_ (.A1(_009_),
    .A2(net149),
    .ZN(_359_));
 AND2_X1 _547_ (.A1(net149),
    .A2(_035_),
    .ZN(_360_));
 AND2_X1 _548_ (.A1(net167),
    .A2(net158),
    .ZN(_361_));
 XOR2_X1 _549_ (.A(_176_),
    .B(_164_),
    .Z(_362_));
 XNOR2_X1 _550_ (.A(net147),
    .B(_189_),
    .ZN(_363_));
 XNOR2_X1 _551_ (.A(_362_),
    .B(_363_),
    .ZN(_364_));
 XNOR2_X1 _552_ (.A(net146),
    .B(_181_),
    .ZN(_365_));
 XNOR2_X1 _553_ (.A(net148),
    .B(_067_),
    .ZN(_366_));
 XNOR2_X1 _554_ (.A(_365_),
    .B(_366_),
    .ZN(_367_));
 XNOR2_X1 _555_ (.A(_364_),
    .B(_367_),
    .ZN(_368_));
 AND2_X1 _556_ (.A1(net24),
    .A2(net25),
    .ZN(_369_));
 AND2_X1 _557_ (.A1(net15),
    .A2(net16),
    .ZN(_370_));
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
 INV_X1 clkload0 (.A(clknet_2_1__leaf_clk));
 INV_X1 clkload1 (.A(clknet_2_2__leaf_clk));
 BUF_X1 input10 (.A(a[2]),
    .Z(net10));
 BUF_X1 input11 (.A(a[3]),
    .Z(net11));
 BUF_X1 input12 (.A(a[4]),
    .Z(net12));
 BUF_X1 input13 (.A(a[5]),
    .Z(net13));
 BUF_X1 input14 (.A(a[6]),
    .Z(net14));
 BUF_X1 input15 (.A(a[7]),
    .Z(net15));
 BUF_X1 input16 (.A(a_signed),
    .Z(net16));
 BUF_X1 input17 (.A(b[0]),
    .Z(net17));
 BUF_X1 input18 (.A(b[1]),
    .Z(net18));
 BUF_X1 input19 (.A(b[2]),
    .Z(net19));
 BUF_X1 input20 (.A(b[3]),
    .Z(net20));
 BUF_X1 input21 (.A(b[4]),
    .Z(net21));
 BUF_X1 input22 (.A(b[5]),
    .Z(net22));
 BUF_X1 input23 (.A(b[6]),
    .Z(net23));
 BUF_X1 input24 (.A(b[7]),
    .Z(net24));
 BUF_X1 input25 (.A(b_signed),
    .Z(net25));
 BUF_X1 input8 (.A(a[0]),
    .Z(net8));
 BUF_X1 input9 (.A(a[1]),
    .Z(net9));
 BUF_X1 output26 (.A(net26),
    .Z(p_out[0]));
 BUF_X1 output27 (.A(net27),
    .Z(p_out[10]));
 BUF_X1 output28 (.A(net28),
    .Z(p_out[11]));
 BUF_X1 output29 (.A(net29),
    .Z(p_out[12]));
 BUF_X1 output30 (.A(net30),
    .Z(p_out[13]));
 BUF_X1 output31 (.A(net31),
    .Z(p_out[14]));
 BUF_X1 output32 (.A(net32),
    .Z(p_out[15]));
 BUF_X1 output33 (.A(net33),
    .Z(p_out[16]));
 BUF_X1 output34 (.A(net34),
    .Z(p_out[17]));
 BUF_X1 output35 (.A(net35),
    .Z(p_out[1]));
 BUF_X1 output36 (.A(net36),
    .Z(p_out[2]));
 BUF_X1 output37 (.A(net37),
    .Z(p_out[3]));
 BUF_X1 output38 (.A(net38),
    .Z(p_out[4]));
 BUF_X1 output39 (.A(net39),
    .Z(p_out[5]));
 BUF_X1 output40 (.A(net40),
    .Z(p_out[6]));
 BUF_X1 output41 (.A(net41),
    .Z(p_out[7]));
 BUF_X1 output42 (.A(net42),
    .Z(p_out[8]));
 BUF_X1 output43 (.A(net43),
    .Z(p_out[9]));
 DFF_X1 \p_out[0]$_DFF_P_  (.D(\p[0] ),
    .CK(clknet_2_2__leaf_clk),
    .Q(net26),
    .QN(_033_));
 DFF_X1 \p_out[10]$_DFF_P_  (.D(\p[10] ),
    .CK(clknet_2_3__leaf_clk),
    .Q(net27),
    .QN(_023_));
 DFF_X1 \p_out[11]$_DFF_P_  (.D(\p[11] ),
    .CK(clknet_2_3__leaf_clk),
    .Q(net28),
    .QN(_022_));
 DFF_X1 \p_out[12]$_DFF_P_  (.D(\p[12] ),
    .CK(clknet_2_3__leaf_clk),
    .Q(net29),
    .QN(_021_));
 DFF_X1 \p_out[13]$_DFF_P_  (.D(\p[13] ),
    .CK(clknet_2_1__leaf_clk),
    .Q(net30),
    .QN(_020_));
 DFF_X1 \p_out[14]$_DFF_P_  (.D(\p[14] ),
    .CK(clknet_2_1__leaf_clk),
    .Q(net31),
    .QN(_019_));
 DFF_X1 \p_out[15]$_DFF_P_  (.D(\p[15] ),
    .CK(clknet_2_1__leaf_clk),
    .Q(net32),
    .QN(_018_));
 DFF_X1 \p_out[16]$_DFF_P_  (.D(\p[16] ),
    .CK(clknet_2_3__leaf_clk),
    .Q(net33),
    .QN(_017_));
 DFF_X1 \p_out[17]$_DFF_P_  (.D(\p[17] ),
    .CK(clknet_2_1__leaf_clk),
    .Q(net34),
    .QN(_034_));
 DFF_X1 \p_out[1]$_DFF_P_  (.D(\p[1] ),
    .CK(clknet_2_3__leaf_clk),
    .Q(net35),
    .QN(_032_));
 DFF_X1 \p_out[2]$_DFF_P_  (.D(\p[2] ),
    .CK(clknet_2_3__leaf_clk),
    .Q(net36),
    .QN(_031_));
 DFF_X1 \p_out[3]$_DFF_P_  (.D(\p[3] ),
    .CK(clknet_2_3__leaf_clk),
    .Q(net37),
    .QN(_030_));
 DFF_X1 \p_out[4]$_DFF_P_  (.D(\p[4] ),
    .CK(clknet_2_3__leaf_clk),
    .Q(net38),
    .QN(_029_));
 DFF_X1 \p_out[5]$_DFF_P_  (.D(\p[5] ),
    .CK(clknet_2_3__leaf_clk),
    .Q(net39),
    .QN(_028_));
 DFF_X1 \p_out[6]$_DFF_P_  (.D(\p[6] ),
    .CK(clknet_2_2__leaf_clk),
    .Q(net40),
    .QN(_027_));
 DFF_X1 \p_out[7]$_DFF_P_  (.D(\p[7] ),
    .CK(clknet_2_2__leaf_clk),
    .Q(net41),
    .QN(_026_));
 DFF_X1 \p_out[8]$_DFF_P_  (.D(\p[8] ),
    .CK(clknet_2_2__leaf_clk),
    .Q(net42),
    .QN(_025_));
 DFF_X1 \p_out[9]$_DFF_P_  (.D(\p[9] ),
    .CK(clknet_2_3__leaf_clk),
    .Q(net43),
    .QN(_024_));
 BUF_X1 place146 (.A(_054_),
    .Z(net146));
 BUF_X1 place147 (.A(_182_),
    .Z(net147));
 BUF_X1 place148 (.A(_108_),
    .Z(net148));
 BUF_X2 place149 (.A(_264_),
    .Z(net149));
 BUF_X1 place150 (.A(_264_),
    .Z(net150));
 BUF_X1 place151 (.A(_265_),
    .Z(net151));
 BUF_X1 place152 (.A(_266_),
    .Z(net152));
 BUF_X1 place153 (.A(_267_),
    .Z(net153));
 BUF_X2 place154 (.A(_268_),
    .Z(net154));
 BUF_X2 place155 (.A(_269_),
    .Z(net155));
 BUF_X4 place156 (.A(_270_),
    .Z(net156));
 BUF_X4 place157 (.A(_271_),
    .Z(net157));
 BUF_X1 place158 (.A(net159),
    .Z(net158));
 BUF_X1 place159 (.A(_272_),
    .Z(net159));
 BUF_X1 place160 (.A(_274_),
    .Z(net160));
 BUF_X1 place161 (.A(_275_),
    .Z(net161));
 BUF_X2 place162 (.A(_276_),
    .Z(net162));
 BUF_X4 place163 (.A(net164),
    .Z(net163));
 BUF_X4 place164 (.A(_277_),
    .Z(net164));
 BUF_X1 place165 (.A(_278_),
    .Z(net165));
 BUF_X1 place166 (.A(_279_),
    .Z(net166));
 BUF_X1 place167 (.A(_280_),
    .Z(net167));
 DFF_X1 \ra[0]$_DFF_P_  (.D(net8),
    .CK(clknet_2_0__leaf_clk),
    .Q(_280_),
    .QN(_016_));
 DFF_X1 \ra[1]$_DFF_P_  (.D(net9),
    .CK(clknet_2_0__leaf_clk),
    .Q(_279_),
    .QN(_015_));
 DFF_X1 \ra[2]$_DFF_P_  (.D(net10),
    .CK(clknet_2_1__leaf_clk),
    .Q(_278_),
    .QN(_014_));
 DFF_X1 \ra[3]$_DFF_P_  (.D(net11),
    .CK(clknet_2_1__leaf_clk),
    .Q(_277_),
    .QN(_013_));
 DFF_X1 \ra[4]$_DFF_P_  (.D(net12),
    .CK(clknet_2_1__leaf_clk),
    .Q(_276_),
    .QN(_012_));
 DFF_X1 \ra[5]$_DFF_P_  (.D(net13),
    .CK(clknet_2_0__leaf_clk),
    .Q(_275_),
    .QN(_011_));
 DFF_X1 \ra[6]$_DFF_P_  (.D(net14),
    .CK(clknet_2_0__leaf_clk),
    .Q(_274_),
    .QN(_010_));
 DFF_X1 \ra[7]$_DFF_P_  (.D(net15),
    .CK(clknet_2_0__leaf_clk),
    .Q(_273_),
    .QN(_009_));
 DFF_X2 \ra[8]$_DFF_P_  (.D(_370_),
    .CK(clknet_2_1__leaf_clk),
    .Q(_263_),
    .QN(_035_));
 DFF_X1 \rb[0]$_DFF_P_  (.D(net17),
    .CK(clknet_2_2__leaf_clk),
    .Q(_272_),
    .QN(_008_));
 DFF_X1 \rb[1]$_DFF_P_  (.D(net18),
    .CK(clknet_2_2__leaf_clk),
    .Q(_271_),
    .QN(_007_));
 DFF_X1 \rb[2]$_DFF_P_  (.D(net19),
    .CK(clknet_2_2__leaf_clk),
    .Q(_270_),
    .QN(_006_));
 DFF_X1 \rb[3]$_DFF_P_  (.D(net20),
    .CK(clknet_2_2__leaf_clk),
    .Q(_269_),
    .QN(_005_));
 DFF_X1 \rb[4]$_DFF_P_  (.D(net21),
    .CK(clknet_2_0__leaf_clk),
    .Q(_268_),
    .QN(_004_));
 DFF_X1 \rb[5]$_DFF_P_  (.D(net22),
    .CK(clknet_2_0__leaf_clk),
    .Q(_267_),
    .QN(_003_));
 DFF_X1 \rb[6]$_DFF_P_  (.D(net23),
    .CK(clknet_2_0__leaf_clk),
    .Q(_266_),
    .QN(_002_));
 DFF_X1 \rb[7]$_DFF_P_  (.D(net24),
    .CK(clknet_2_0__leaf_clk),
    .Q(_265_),
    .QN(_001_));
 DFF_X1 \rb[8]$_DFF_P_  (.D(_369_),
    .CK(clknet_2_0__leaf_clk),
    .Q(_264_),
    .QN(_000_));
 BUF_X1 rebuffer221 (.A(_268_),
    .Z(net221));
 BUF_X1 rebuffer222 (.A(_268_),
    .Z(net222));
endmodule
module ALU_18_0_18_0_18_KOGGE_STONE (A,
    B,
    BI,
    CI,
    CO,
    X,
    Y);
 input [17:0] A;
 input [17:0] B;
 input BI;
 input CI;
 output [17:0] CO;
 output [17:0] X;
 output [17:0] Y;

 wire net127;
 wire _037_;
 wire net126;
 wire net125;
 wire net137;
 wire net123;
 wire net122;
 wire net121;
 wire _036_;
 wire net120;
 wire net124;
 wire net119;
 wire net118;
 wire net115;
 wire net114;
 wire net116;
 wire net113;
 wire net112;
 wire net110;
 wire _017_;
 wire _035_;
 wire net111;
 wire _016_;
 wire _015_;
 wire net107;
 wire _014_;
 wire _020_;
 wire net106;
 wire _013_;
 wire _021_;
 wire _012_;
 wire _022_;
 wire _011_;
 wire _023_;
 wire _010_;
 wire _024_;
 wire _009_;
 wire _025_;
 wire _008_;
 wire _026_;
 wire _007_;
 wire _027_;
 wire _006_;
 wire _028_;
 wire _005_;
 wire _029_;
 wire _004_;
 wire _030_;
 wire _003_;
 wire _031_;
 wire _002_;
 wire _032_;
 wire _001_;
 wire _033_;
 wire _000_;
 wire _034_;
 wire _018_;
 wire _019_;
 wire _038_;
 wire _039_;
 wire _040_;
 wire _041_;
 wire _042_;
 wire _107_;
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
 wire net129;
 wire net128;
 wire net131;
 wire net134;
 wire net130;
 wire net132;
 wire net133;
 wire net135;
 wire net136;
 wire net138;
 wire net144;
 wire net139;
 wire net140;
 wire net141;
 wire net142;
 wire net143;
 wire net145;
 wire net105;
 wire net108;
 wire net117;
 wire net171;
 wire net189;
 wire net193;
 wire net194;
 wire net217;
 wire net218;
 wire net223;
 wire net224;
 wire net226;
 wire net231;

 FA_X1 _108_ (.A(A[1]),
    .B(CO[0]),
    .CI(_019_),
    .CO(CO[1]),
    .S(Y[1]));
 FA_X1 _109_ (.A(A[0]),
    .B(CI),
    .CI(_018_),
    .CO(CO[0]),
    .S(Y[0]));
 HA_X1 _110_ (.A(A[16]),
    .B(_034_),
    .CO(_000_),
    .S(X[16]));
 HA_X1 _111_ (.A(A[15]),
    .B(_033_),
    .CO(_001_),
    .S(X[15]));
 HA_X1 _112_ (.A(A[14]),
    .B(_032_),
    .CO(_002_),
    .S(X[14]));
 HA_X1 _113_ (.A(A[13]),
    .B(_031_),
    .CO(_003_),
    .S(X[13]));
 HA_X1 _114_ (.A(A[12]),
    .B(_030_),
    .CO(_004_),
    .S(X[12]));
 HA_X1 _115_ (.A(A[11]),
    .B(_029_),
    .CO(_005_),
    .S(X[11]));
 HA_X1 _116_ (.A(A[10]),
    .B(_028_),
    .CO(_006_),
    .S(X[10]));
 HA_X1 _117_ (.A(A[9]),
    .B(_027_),
    .CO(_007_),
    .S(X[9]));
 HA_X1 _118_ (.A(A[8]),
    .B(_026_),
    .CO(_008_),
    .S(X[8]));
 HA_X1 _119_ (.A(_025_),
    .B(A[7]),
    .CO(_009_),
    .S(X[7]));
 HA_X1 _120_ (.A(A[6]),
    .B(_024_),
    .CO(_010_),
    .S(X[6]));
 HA_X1 _121_ (.A(A[5]),
    .B(_023_),
    .CO(_011_),
    .S(X[5]));
 HA_X1 _122_ (.A(A[4]),
    .B(_022_),
    .CO(_012_),
    .S(X[4]));
 HA_X1 _123_ (.A(A[3]),
    .B(_021_),
    .CO(_013_),
    .S(X[3]));
 HA_X1 _124_ (.A(A[2]),
    .B(_020_),
    .CO(_014_),
    .S(X[2]));
 HA_X1 _125_ (.A(A[1]),
    .B(_019_),
    .CO(_015_),
    .S(X[1]));
 HA_X1 _126_ (.A(A[0]),
    .B(_018_),
    .CO(_016_),
    .S(X[0]));
 HA_X1 _127_ (.A(A[17]),
    .B(_035_),
    .CO(_017_),
    .S(X[17]));
 XOR2_X1 _128_ (.A(BI),
    .B(B[0]),
    .Z(_018_));
 XOR2_X1 _129_ (.A(BI),
    .B(B[1]),
    .Z(_019_));
 XOR2_X1 _130_ (.A(BI),
    .B(B[2]),
    .Z(_020_));
 XOR2_X1 _131_ (.A(BI),
    .B(B[3]),
    .Z(_021_));
 XOR2_X1 _132_ (.A(BI),
    .B(B[4]),
    .Z(_022_));
 XOR2_X1 _133_ (.A(BI),
    .B(B[5]),
    .Z(_023_));
 XOR2_X2 _134_ (.A(BI),
    .B(B[6]),
    .Z(_024_));
 XOR2_X2 _135_ (.A(B[7]),
    .B(BI),
    .Z(_025_));
 XOR2_X1 _136_ (.A(BI),
    .B(B[8]),
    .Z(_026_));
 XOR2_X2 _137_ (.A(BI),
    .B(B[9]),
    .Z(_027_));
 XOR2_X2 _138_ (.A(B[10]),
    .B(BI),
    .Z(_028_));
 XOR2_X2 _139_ (.A(B[11]),
    .B(BI),
    .Z(_029_));
 XOR2_X2 _140_ (.A(BI),
    .B(B[12]),
    .Z(_030_));
 XOR2_X2 _141_ (.A(BI),
    .B(B[13]),
    .Z(_031_));
 XOR2_X2 _142_ (.A(BI),
    .B(B[14]),
    .Z(_032_));
 XOR2_X2 _143_ (.A(BI),
    .B(B[15]),
    .Z(_033_));
 XOR2_X2 _144_ (.A(BI),
    .B(B[16]),
    .Z(_034_));
 XOR2_X1 _145_ (.A(BI),
    .B(B[17]),
    .Z(_035_));
 AOI21_X1 _146_ (.A(_014_),
    .B1(X[2]),
    .B2(_015_),
    .ZN(_036_));
 NAND3_X1 _147_ (.A1(CO[0]),
    .A2(X[2]),
    .A3(X[1]),
    .ZN(_037_));
 NAND2_X1 _148_ (.A1(_036_),
    .A2(_037_),
    .ZN(CO[2]));
 AND2_X1 _149_ (.A1(X[2]),
    .A2(X[3]),
    .ZN(_038_));
 INV_X1 _150_ (.A(_039_),
    .ZN(CO[3]));
 AOI221_X1 _151_ (.A(_013_),
    .B1(X[3]),
    .B2(_014_),
    .C1(_038_),
    .C2(CO[1]),
    .ZN(_039_));
 AOI21_X1 _152_ (.A(_012_),
    .B1(X[4]),
    .B2(_013_),
    .ZN(_040_));
 NAND2_X1 _153_ (.A1(X[3]),
    .A2(X[4]),
    .ZN(_041_));
 NAND4_X1 _154_ (.A1(X[2]),
    .A2(X[1]),
    .A3(X[3]),
    .A4(X[4]),
    .ZN(_042_));
 OAI221_X1 _155_ (.A(_040_),
    .B1(_041_),
    .B2(_036_),
    .C1(_042_),
    .C2(_107_),
    .ZN(CO[4]));
 AOI21_X1 _156_ (.A(_011_),
    .B1(X[5]),
    .B2(_012_),
    .ZN(_043_));
 NAND2_X1 _157_ (.A1(X[4]),
    .A2(X[5]),
    .ZN(_044_));
 OR2_X1 _158_ (.A1(_039_),
    .A2(_044_),
    .ZN(_045_));
 AND2_X1 _159_ (.A1(_043_),
    .A2(_045_),
    .ZN(_046_));
 INV_X1 _160_ (.A(_046_),
    .ZN(CO[5]));
 NAND2_X1 _161_ (.A1(X[5]),
    .A2(net128),
    .ZN(_047_));
 NOR2_X1 _162_ (.A1(_041_),
    .A2(_047_),
    .ZN(_048_));
 AOI21_X4 _163_ (.A(_010_),
    .B1(X[6]),
    .B2(_011_),
    .ZN(_049_));
 OAI21_X2 _164_ (.A(_049_),
    .B1(_047_),
    .B2(_040_),
    .ZN(_050_));
 AOI21_X4 _165_ (.A(_050_),
    .B1(_048_),
    .B2(CO[2]),
    .ZN(_051_));
 INV_X1 _166_ (.A(net111),
    .ZN(CO[6]));
 NAND2_X2 _167_ (.A1(net129),
    .A2(net131),
    .ZN(_052_));
 OR2_X1 _168_ (.A1(_044_),
    .A2(_052_),
    .ZN(_053_));
 AOI21_X2 _169_ (.A(_009_),
    .B1(net194),
    .B2(_010_),
    .ZN(_054_));
 OAI221_X2 _170_ (.A(_054_),
    .B1(_052_),
    .B2(_043_),
    .C1(_039_),
    .C2(_053_),
    .ZN(CO[7]));
 AOI21_X4 _171_ (.A(_008_),
    .B1(net134),
    .B2(_009_),
    .ZN(_055_));
 NAND2_X1 _172_ (.A1(X[7]),
    .A2(X[8]),
    .ZN(_056_));
 OAI21_X4 _173_ (.A(_055_),
    .B1(_056_),
    .B2(_049_),
    .ZN(_057_));
 NOR2_X1 _174_ (.A1(_047_),
    .A2(net126),
    .ZN(_058_));
 AOI21_X4 _175_ (.A(_057_),
    .B1(_058_),
    .B2(CO[4]),
    .ZN(_059_));
 INV_X1 _176_ (.A(net193),
    .ZN(CO[8]));
 AOI21_X4 _177_ (.A(_007_),
    .B1(net223),
    .B2(_008_),
    .ZN(_060_));
 NAND2_X4 _178_ (.A1(net133),
    .A2(net135),
    .ZN(_061_));
 OAI21_X4 _179_ (.A(_060_),
    .B1(_061_),
    .B2(_054_),
    .ZN(_062_));
 AND4_X2 _180_ (.A1(net129),
    .A2(net131),
    .A3(net133),
    .A4(net135),
    .ZN(_063_));
 INV_X1 _181_ (.A(_063_),
    .ZN(_064_));
 AOI21_X4 _182_ (.A(net114),
    .B1(net125),
    .B2(net107),
    .ZN(_065_));
 INV_X1 _183_ (.A(net106),
    .ZN(CO[9]));
 AOI21_X2 _184_ (.A(_006_),
    .B1(net226),
    .B2(_007_),
    .ZN(_066_));
 NAND2_X2 _185_ (.A1(X[9]),
    .A2(net226),
    .ZN(_067_));
 OAI21_X1 _186_ (.A(_066_),
    .B1(net122),
    .B2(net127),
    .ZN(_068_));
 OR2_X4 _187_ (.A1(_067_),
    .A2(_056_),
    .ZN(_069_));
 OAI221_X2 _188_ (.A(net124),
    .B1(net122),
    .B2(net127),
    .C1(_069_),
    .C2(_051_),
    .ZN(CO[10]));
 AOI21_X4 _189_ (.A(_005_),
    .B1(net138),
    .B2(_006_),
    .ZN(_070_));
 NAND2_X1 _190_ (.A1(net137),
    .A2(X[11]),
    .ZN(_071_));
 OAI21_X2 _191_ (.A(_070_),
    .B1(_071_),
    .B2(_060_),
    .ZN(_072_));
 NOR2_X2 _192_ (.A1(_061_),
    .A2(_071_),
    .ZN(_073_));
 AOI21_X4 _193_ (.A(_072_),
    .B1(_073_),
    .B2(CO[7]),
    .ZN(_074_));
 INV_X1 _194_ (.A(_074_),
    .ZN(CO[11]));
 AOI21_X1 _195_ (.A(_004_),
    .B1(X[12]),
    .B2(_005_),
    .ZN(_075_));
 NAND2_X2 _196_ (.A1(X[12]),
    .A2(X[11]),
    .ZN(_076_));
 OAI21_X1 _197_ (.A(_075_),
    .B1(net119),
    .B2(_066_),
    .ZN(_077_));
 OR2_X4 _198_ (.A1(_076_),
    .A2(_067_),
    .ZN(_078_));
 OAI221_X1 _199_ (.A(net120),
    .B1(net119),
    .B2(net123),
    .C1(_078_),
    .C2(_059_),
    .ZN(CO[12]));
 AOI21_X1 _200_ (.A(_003_),
    .B1(X[13]),
    .B2(_004_),
    .ZN(_079_));
 NAND2_X1 _201_ (.A1(X[12]),
    .A2(X[13]),
    .ZN(_080_));
 OAI21_X1 _202_ (.A(_079_),
    .B1(net118),
    .B2(_070_),
    .ZN(_081_));
 NOR2_X1 _203_ (.A1(net121),
    .A2(net118),
    .ZN(_082_));
 OR2_X2 _204_ (.A1(_071_),
    .A2(_080_),
    .ZN(_083_));
 NOR2_X2 _205_ (.A1(_064_),
    .A2(_083_),
    .ZN(_084_));
 AOI221_X2 _206_ (.A(_081_),
    .B1(_062_),
    .B2(_082_),
    .C1(_084_),
    .C2(CO[5]),
    .ZN(_085_));
 INV_X1 _207_ (.A(net105),
    .ZN(CO[13]));
 AOI21_X1 _208_ (.A(_002_),
    .B1(X[14]),
    .B2(_003_),
    .ZN(_086_));
 NAND2_X2 _209_ (.A1(X[13]),
    .A2(X[14]),
    .ZN(_087_));
 OAI21_X1 _210_ (.A(_086_),
    .B1(net117),
    .B2(_075_),
    .ZN(_088_));
 NOR2_X1 _211_ (.A1(net119),
    .A2(net117),
    .ZN(_089_));
 AOI21_X1 _212_ (.A(_088_),
    .B1(_089_),
    .B2(_068_),
    .ZN(_090_));
 OR3_X2 _213_ (.A1(_069_),
    .A2(_076_),
    .A3(_087_),
    .ZN(_091_));
 OAI21_X2 _214_ (.A(_090_),
    .B1(_091_),
    .B2(net110),
    .ZN(CO[14]));
 AOI21_X2 _215_ (.A(_001_),
    .B1(net218),
    .B2(_002_),
    .ZN(_092_));
 NAND2_X2 _216_ (.A1(X[14]),
    .A2(net218),
    .ZN(_093_));
 OAI21_X1 _217_ (.A(_092_),
    .B1(_093_),
    .B2(_079_),
    .ZN(_094_));
 NOR2_X2 _218_ (.A1(_093_),
    .A2(_080_),
    .ZN(_095_));
 AND2_X2 _219_ (.A1(_073_),
    .A2(_095_),
    .ZN(_096_));
 AOI221_X2 _220_ (.A(_094_),
    .B1(net113),
    .B2(_072_),
    .C1(_096_),
    .C2(CO[7]),
    .ZN(_097_));
 INV_X1 _221_ (.A(net171),
    .ZN(CO[15]));
 NAND2_X1 _222_ (.A1(X[16]),
    .A2(X[15]),
    .ZN(_098_));
 NOR2_X1 _223_ (.A1(_087_),
    .A2(_098_),
    .ZN(_099_));
 AOI21_X1 _224_ (.A(_000_),
    .B1(X[16]),
    .B2(_001_),
    .ZN(_100_));
 OAI21_X1 _225_ (.A(_100_),
    .B1(_098_),
    .B2(_086_),
    .ZN(_101_));
 AOI21_X1 _226_ (.A(_101_),
    .B1(_099_),
    .B2(_077_),
    .ZN(_102_));
 OR3_X4 _227_ (.A1(_078_),
    .A2(_087_),
    .A3(_098_),
    .ZN(_103_));
 OAI21_X4 _228_ (.A(_102_),
    .B1(_103_),
    .B2(net108),
    .ZN(CO[16]));
 NAND2_X1 _229_ (.A1(net143),
    .A2(X[17]),
    .ZN(_104_));
 AOI21_X1 _230_ (.A(_017_),
    .B1(X[17]),
    .B2(net145),
    .ZN(_105_));
 OR2_X1 _231_ (.A1(net115),
    .A2(_104_),
    .ZN(_106_));
 OAI221_X1 _232_ (.A(_105_),
    .B1(_106_),
    .B2(net105),
    .C1(net116),
    .C2(_104_),
    .ZN(CO[17]));
 INV_X1 _233_ (.A(CO[0]),
    .ZN(_107_));
 XOR2_X1 _234_ (.A(CO[1]),
    .B(X[2]),
    .Z(Y[2]));
 XOR2_X1 _235_ (.A(X[3]),
    .B(CO[2]),
    .Z(Y[3]));
 XNOR2_X1 _236_ (.A(X[4]),
    .B(_039_),
    .ZN(Y[4]));
 XOR2_X1 _237_ (.A(X[5]),
    .B(CO[4]),
    .Z(Y[5]));
 XNOR2_X1 _238_ (.A(net128),
    .B(net112),
    .ZN(Y[6]));
 XNOR2_X1 _239_ (.A(net130),
    .B(net111),
    .ZN(Y[7]));
 XOR2_X1 _240_ (.A(CO[7]),
    .B(net132),
    .Z(Y[8]));
 XNOR2_X2 _241_ (.A(net189),
    .B(net231),
    .ZN(Y[9]));
 XNOR2_X2 _242_ (.A(net136),
    .B(_065_),
    .ZN(Y[10]));
 XOR2_X1 _243_ (.A(CO[10]),
    .B(net138),
    .Z(Y[11]));
 XNOR2_X1 _244_ (.A(net139),
    .B(_074_),
    .ZN(Y[12]));
 XOR2_X1 _245_ (.A(net140),
    .B(CO[12]),
    .Z(Y[13]));
 XNOR2_X1 _246_ (.A(net141),
    .B(_085_),
    .ZN(Y[14]));
 XOR2_X1 _247_ (.A(CO[14]),
    .B(net142),
    .Z(Y[15]));
 XNOR2_X1 _248_ (.A(net144),
    .B(_097_),
    .ZN(Y[16]));
 XOR2_X1 _249_ (.A(CO[16]),
    .B(X[17]),
    .Z(Y[17]));
 BUF_X1 place105 (.A(_085_),
    .Z(net105));
 BUF_X1 place106 (.A(_065_),
    .Z(net106));
 BUF_X1 place107 (.A(CO[5]),
    .Z(net107));
 BUF_X2 place108 (.A(_059_),
    .Z(net108));
 BUF_X2 place110 (.A(_051_),
    .Z(net110));
 BUF_X4 place111 (.A(_051_),
    .Z(net111));
 BUF_X1 place112 (.A(_046_),
    .Z(net112));
 BUF_X2 place113 (.A(_095_),
    .Z(net113));
 BUF_X4 place114 (.A(_062_),
    .Z(net114));
 BUF_X1 place115 (.A(net217),
    .Z(net115));
 BUF_X1 place116 (.A(_092_),
    .Z(net116));
 BUF_X2 place117 (.A(_087_),
    .Z(net117));
 BUF_X1 place118 (.A(_080_),
    .Z(net118));
 BUF_X1 place119 (.A(_076_),
    .Z(net119));
 BUF_X1 place120 (.A(_075_),
    .Z(net120));
 BUF_X1 place121 (.A(_071_),
    .Z(net121));
 BUF_X2 place122 (.A(_067_),
    .Z(net122));
 BUF_X1 place123 (.A(_066_),
    .Z(net123));
 BUF_X1 place124 (.A(_066_),
    .Z(net124));
 BUF_X2 place125 (.A(_063_),
    .Z(net125));
 BUF_X1 place126 (.A(_056_),
    .Z(net126));
 BUF_X4 place127 (.A(_055_),
    .Z(net127));
 BUF_X1 place128 (.A(net129),
    .Z(net128));
 BUF_X2 place129 (.A(X[6]),
    .Z(net129));
 BUF_X1 place130 (.A(net131),
    .Z(net130));
 BUF_X4 place131 (.A(net194),
    .Z(net131));
 BUF_X4 place132 (.A(net133),
    .Z(net132));
 BUF_X8 place133 (.A(net134),
    .Z(net133));
 BUF_X4 place134 (.A(X[8]),
    .Z(net134));
 BUF_X4 place135 (.A(net224),
    .Z(net135));
 BUF_X1 place136 (.A(net226),
    .Z(net136));
 BUF_X1 place137 (.A(net226),
    .Z(net137));
 BUF_X2 place138 (.A(X[11]),
    .Z(net138));
 BUF_X1 place139 (.A(X[12]),
    .Z(net139));
 BUF_X1 place140 (.A(X[13]),
    .Z(net140));
 BUF_X1 place141 (.A(X[14]),
    .Z(net141));
 BUF_X1 place142 (.A(net218),
    .Z(net142));
 BUF_X1 place143 (.A(X[16]),
    .Z(net143));
 BUF_X1 place144 (.A(X[16]),
    .Z(net144));
 BUF_X1 place145 (.A(_000_),
    .Z(net145));
 BUF_X1 rebuffer171 (.A(_097_),
    .Z(net171));
 BUF_X1 rebuffer189 (.A(net135),
    .Z(net189));
 BUF_X1 rebuffer193 (.A(net231),
    .Z(net193));
 BUF_X2 rebuffer194 (.A(X[7]),
    .Z(net194));
 BUF_X1 rebuffer217 (.A(_093_),
    .Z(net217));
 BUF_X4 rebuffer218 (.A(X[15]),
    .Z(net218));
 BUF_X2 rebuffer223 (.A(X[9]),
    .Z(net223));
 BUF_X2 rebuffer224 (.A(X[9]),
    .Z(net224));
 BUF_X2 rebuffer226 (.A(X[10]),
    .Z(net226));
 BUF_X4 rebuffer231 (.A(_059_),
    .Z(net231));
endmodule
