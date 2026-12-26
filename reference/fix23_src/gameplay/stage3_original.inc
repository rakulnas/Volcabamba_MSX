/* Generated only from reference/start_descompilado.hsp. Native ranges audited for AREA-3. */
static s32 hsp3_v27;
static s16 hsp3_v28;
static u16 hsp3_v74;
static s16 hsp3_v75;
static s16 hsp3_v106;
static s16 hsp3_v107;
static s16 hsp3_v108;
static s16 hsp3_v109;
static s16 hsp3_v133;
static u16 hsp3_v142;
static s16 hsp3_v154;
static s16 hsp3_v155;
static s16 hsp3_v156;
static s16 hsp3_v157;
static s16 hsp3_v158;
static s16 hsp3_v159;
static s16 hsp3_v160;
static s16 hsp3_v161;
static s16 hsp3_v162;
static s16 hsp3_v163;
static u16 hsp3_v174;
static void hsp3_label_164(void);
static void hsp3_label_165(void);
static void hsp3_label_166(void);
static void hsp3_label_167(void);
static void hsp3_label_168(void);
static void hsp3_label_169(void);
static void hsp3_label_170(void);
static void hsp3_label_171(void);
static void hsp3_label_172(void);
static void hsp3_label_173(void);
static void hsp3_label_174(void);
static void hsp3_label_175(void);
static void hsp3_label_176(void);
static void hsp3_label_177(void);
static void hsp3_label_178(void);
static void hsp3_label_179(void);
static void hsp3_label_180(void);
static void hsp3_label_181(void);
static void hsp3_label_285(void);
static void hsp3_label_286(void);
static void hsp3_label_287(void);
static void hsp3_label_288(void);
static void hsp3_label_289(void);
static void hsp3_label_290(void);
static void hsp3_label_291(void);
static void hsp3_label_292(void);
static void hsp3_label_293(void);
static void hsp3_label_313(void);
static void hsp3_label_314(void);
static void hsp3_label_315(void);
static void hsp3_label_316(void);
static void hsp3_label_317(void);
static void hsp3_label_318(void);
static void hsp3_label_319(void);
static void hsp3_label_320(void);
static void hsp3_label_389(void);
static void hsp3_label_390(void);
static void hsp3_label_391(void);
static void hsp3_label_392(void);
static void hsp3_label_393(void);
static void hsp3_label_394(void);
static void hsp3_label_395(void);
static void hsp3_label_396(void);
static void hsp3_label_397(void);
static void hsp3_label_398(void);
static void hsp3_label_399(void);
static void hsp3_label_400(void);
static void hsp3_label_401(void);
static void hsp3_label_402(void);
static void hsp3_label_472(void);
static void hsp3_label_473(void);
static void hsp3_label_474(void);
static void hsp3_label_475(void);
static void hsp3_label_476(void);
static void hsp3_label_477(void);
static void hsp3_label_478(void);
static void hsp3_label_479(void);
static void hsp3_label_480(void);
static void hsp3_label_481(void);
static void hsp3_label_482(void);
static void hsp3_label_483(void);
static void hsp3_label_484(void);
static void hsp3_label_485(void);
static void hsp3_label_486(void);
static void hsp3_label_487(void);
static void hsp3_label_488(void);
static void hsp3_label_489(void);
static void hsp3_label_490(void);
static void hsp3_label_491(void);
static void hsp3_label_492(void);
static void hsp3_label_493(void);
static void hsp3_label_616(void);
static void hsp3_label_617(void);
static void hsp3_label_618(void);
static void hsp3_label_619(void);
static void hsp3_label_620(void);
/* Original label_164, unmodified branch/timer values. */
static void hsp3_label_164(void){
hsp3_v160=off346(hsp3_v74,hsp3_v28,hsp3_v108,hsp3_v109);
if ( hsp3_v160 == 1 ) {
return;
}
if ( en_param[hsp3_v28] >= 8 ) {
hsp3_label_165();return;
}
if ( en_state[hsp3_v28] == 1 ) {
es_set(hsp3_v74, hsp3_v108, hsp3_v109, 219);
es_type(hsp3_v74, 32);
es_aim(hsp3_v74, pl_x, pl_y, 500);
}
if ( en_state[hsp3_v28] == 12 ) {
es_set(hsp3_v74, hsp3_v108, hsp3_v109, 219);
es_type(hsp3_v74, 32);
}
en_state[hsp3_v28]++;
if ( en_state[hsp3_v28] > 18 ) {
en_state[hsp3_v28] = 1;
en_param[hsp3_v28]++;
}
return;
}

/* Original label_165, unmodified branch/timer values. */
static void hsp3_label_165(void){
hsp3_v27 = 232;
if ( en_state[hsp3_v28] >= 6 ) {
hsp3_v27 = 233;
}
es_set(hsp3_v74, hsp3_v108, hsp3_v109, hsp3_v27);
es_type(hsp3_v74, 32);
en_state[hsp3_v28]++;
if ( en_state[hsp3_v28] <= 10 ) {
return;
}
es_kill(hsp3_v74);
en_state[hsp3_v28] = 0;
return;
}

/* Original label_166, unmodified branch/timer values. */
static void hsp3_label_166(void){
hsp3_v160=off346(hsp3_v74,hsp3_v28,hsp3_v108,hsp3_v109);
if ( hsp3_v160 == 1 ) {
return;
}
hsp3_v27 = en_param[hsp3_v28];
hsp3_v108 = hebi_x[hsp3_v27];
hsp3_v109 = hebi_y[hsp3_v27];
hsp3_v108 -= 8;
hsp3_v109 -= 8;
es_set(hsp3_v74, hsp3_v108, hsp3_v109, 221);
es_type(hsp3_v74, 32);
en_param[hsp3_v28]++;
if ( en_param[hsp3_v28] > (HEBI_COUNT-1) ) {
en_param[hsp3_v28] = (HEBI_COUNT-1);
}
if ( (scroll_col*89) < 14151 ) {
return;
}
en_state[hsp3_v28] = 0;
es_set(hsp3_v74, hsp3_v108, hsp3_v109, 240);
es_flag(hsp3_v74, 10);
es_adir(hsp3_v74, 9, 2000);
hsp3_v133 = 6;
se(hsp3_v133);
return;
}

/* Original label_167, unmodified branch/timer values. */
static void hsp3_label_167(void){
hsp3_v160=off346(hsp3_v74,hsp3_v28,hsp3_v108,hsp3_v109);
if ( hsp3_v160 == 1 ) {
return;
}
hsp3_v27 = en_param[hsp3_v28];
hsp3_v108 = hebi_x[hsp3_v27];
hsp3_v109 = hebi_y[hsp3_v27];
es_set(hsp3_v74, hsp3_v108, hsp3_v109, 222);
es_type(hsp3_v74, 32);
en_param[hsp3_v28]++;
if ( en_param[hsp3_v28] > (HEBI_COUNT-1) ) {
en_param[hsp3_v28] = (HEBI_COUNT-1);
}
if ( (scroll_col*89) < 14151 ) {
return;
}
en_state[hsp3_v28] = 0;
es_set(hsp3_v74, hsp3_v108, hsp3_v109, 241);
es_flag(hsp3_v74, 10);
if ( hsp3_v74 == 121 ) {
es_adir(hsp3_v74, 12, 2100);
}
if ( hsp3_v74 == 122 ) {
es_adir(hsp3_v74, 14, 2200);
}
if ( hsp3_v74 == 123 ) {
es_adir(hsp3_v74, 16, 2200);
}
if ( hsp3_v74 == 124 ) {
es_adir(hsp3_v74, 18, 2200);
}
if ( hsp3_v74 == 125 ) {
es_adir(hsp3_v74, 20, 2100);
}
if ( hsp3_v74 == 126 ) {
es_adir(hsp3_v74, 23, 2000);
}
return;
}

/* Original label_168, unmodified branch/timer values. */
static void hsp3_label_168(void){
hsp3_v160=off346(hsp3_v74,hsp3_v28,hsp3_v108,hsp3_v109);
if ( hsp3_v160 == 1 ) {
return;
}
hsp3_v75 = 2 - en_param[hsp3_v28];
hsp3_v108 += hsp3_v75;
if ( en_state[hsp3_v28] <= 4 ) {
hsp3_v109 -= 8;
hsp3_label_169();return;
}
if ( en_state[hsp3_v28] <= 10 ) {
hsp3_v109 -= 8;
hsp3_label_169();return;
}
if ( en_state[hsp3_v28] <= 16 ) {
hsp3_v109 -= 6;
hsp3_label_169();return;
}
if ( en_state[hsp3_v28] <= 22 ) {
hsp3_v109 -= 4;
hsp3_label_169();return;
}
if ( en_state[hsp3_v28] <= 28 ) {
hsp3_v109 -= 2;
hsp3_label_169();return;
}
if ( en_state[hsp3_v28] <= 34 ) {
hsp3_label_169();return;
}
if ( en_state[hsp3_v28] <= 40 ) {
hsp3_v109 += 2;
hsp3_label_169();return;
}
if ( en_state[hsp3_v28] <= 46 ) {
hsp3_v109 += 4;
hsp3_label_169();return;
}
if ( en_state[hsp3_v28] <= 52 ) {
hsp3_v109 += 6;
hsp3_label_169();return;
}
if ( en_state[hsp3_v28] <= 58 ) {
hsp3_v109 += 8;
hsp3_label_169();return;
}
hsp3_v109 += 8;
hsp3_label_169();return;
}

/* Original label_169, unmodified branch/timer values. */
static void hsp3_label_169(void){
hsp3_v27 = 230;
if ( anim8 == 2 || anim8 == 3 || anim8 == 6 || anim8 == 7 ) {
hsp3_v27 = 231;
}
es_set(hsp3_v74, hsp3_v108, hsp3_v109, hsp3_v27);
es_type(hsp3_v74, 32);
en_state[hsp3_v28]++;
if ( en_state[hsp3_v28] > 59 ) {
en_state[hsp3_v28] = 59;
}
hsp3_v162 = 16;
hsp3_v161 = 16;
hsp3_v163=view_attr((hsp3_v108-64+hsp3_v162)/16,(hsp3_v109-64+hsp3_v161)/16);
if ( hsp3_v163 == 1 || hsp3_v163 == 4 || hsp3_v163 == 5 ) {
es_kill(hsp3_v74);
en_state[hsp3_v28] = 0;
}
return;
}

/* Original label_170, unmodified branch/timer values. */
static void hsp3_label_170(void){
hsp3_v160=off346(hsp3_v74,hsp3_v28,hsp3_v108,hsp3_v109);
if ( hsp3_v160 == 1 ) {
return;
}
hsp3_v75 = 2 - en_param[hsp3_v28];
hsp3_v108 += hsp3_v75;
if ( en_state[hsp3_v28] <= 4 ) {
hsp3_v109 += 8;
hsp3_label_171();return;
}
if ( en_state[hsp3_v28] <= 10 ) {
hsp3_v109 += 8;
hsp3_label_171();return;
}
if ( en_state[hsp3_v28] <= 16 ) {
hsp3_v109 += 6;
hsp3_label_171();return;
}
if ( en_state[hsp3_v28] <= 22 ) {
hsp3_v109 += 4;
hsp3_label_171();return;
}
if ( en_state[hsp3_v28] <= 28 ) {
hsp3_v109 += 2;
hsp3_label_171();return;
}
if ( en_state[hsp3_v28] <= 34 ) {
hsp3_label_171();return;
}
if ( en_state[hsp3_v28] <= 40 ) {
hsp3_v109 -= 2;
hsp3_label_171();return;
}
if ( en_state[hsp3_v28] <= 46 ) {
hsp3_v109 -= 4;
hsp3_label_171();return;
}
if ( en_state[hsp3_v28] <= 52 ) {
hsp3_v109 -= 6;
hsp3_label_171();return;
}
if ( en_state[hsp3_v28] <= 58 ) {
hsp3_v109 -= 8;
hsp3_label_171();return;
}
hsp3_v109 -= 8;
hsp3_label_171();return;
}

/* Original label_171, unmodified branch/timer values. */
static void hsp3_label_171(void){
hsp3_v27 = 230;
if ( anim8 == 2 || anim8 == 3 || anim8 == 6 || anim8 == 7 ) {
hsp3_v27 = 231;
}
es_set(hsp3_v74, hsp3_v108, hsp3_v109, hsp3_v27);
es_type(hsp3_v74, 32);
en_state[hsp3_v28]++;
if ( en_state[hsp3_v28] > 59 ) {
en_state[hsp3_v28] = 59;
}
hsp3_v162 = 16;
hsp3_v161 = 16;
hsp3_v163=view_attr((hsp3_v108-64+hsp3_v162)/16,(hsp3_v109-64+hsp3_v161)/16);
if ( hsp3_v163 == 1 || hsp3_v163 == 4 || hsp3_v163 == 5 ) {
es_kill(hsp3_v74);
en_state[hsp3_v28] = 0;
}
return;
}

/* Original label_172, unmodified branch/timer values. */
static void hsp3_label_172(void){
hsp3_v160=off346(hsp3_v74,hsp3_v28,hsp3_v108,hsp3_v109);
if ( hsp3_v160 == 1 ) {
return;
}
if ( en_state[hsp3_v28] == 1 ) {
es_set(hsp3_v74, hsp3_v108, hsp3_v109, 225);
es_type(hsp3_v74, 32);
es_aim(hsp3_v74, pl_x, pl_y, 700);
en_state[hsp3_v28] = 2;
}
return;
}

/* Original label_173, unmodified branch/timer values. */
static void hsp3_label_173(void){
hsp3_v160=off346(hsp3_v74,hsp3_v28,hsp3_v108,hsp3_v109);
if ( hsp3_v160 == 1 ) {
return;
}
if ( en_state[hsp3_v28] > 1 ) {
return;
}
es_set(hsp3_v74, hsp3_v108, hsp3_v109, 259);
es_aim(hsp3_v74, pl_x + 4, pl_y + 4, 600);
es_type(hsp3_v74, 128);
en_state[hsp3_v28] = 2;
return;
}

/* Original label_174, unmodified branch/timer values. */
static void hsp3_label_174(void){
hsp3_v160=off346(hsp3_v74,hsp3_v28,hsp3_v108,hsp3_v109);
if ( hsp3_v160 == 1 ) {
return;
}
hsp3_v108 += 4;
hsp3_v27 = 247;
if ( anim8 == 2 || anim8 == 3 || anim8 == 6 || anim8 == 7 ) {
hsp3_v27 = 248;
}
es_set(hsp3_v74, hsp3_v108, hsp3_v109, hsp3_v27);
if ( hsp3_v108 < 568 ) {
return;
}
hsp3_v162 = hsp3_v108 - 8;
hsp3_v161 = hsp3_v109 + 2;
hsp3_v154 = 33;
hsp3_v157 = 0;
hsp3_v158 = 1;
hsp3_v159 = 0;
spawn349(hsp3_v154,hsp3_v162,hsp3_v161,hsp3_v157,hsp3_v158,hsp3_v159);
hsp3_v162 = hsp3_v108 - 2;
hsp3_v161 = hsp3_v109 - 12;
hsp3_v154 = 33;
hsp3_v157 = 0;
hsp3_v158 = 1;
hsp3_v159 = 1;
spawn349(hsp3_v154,hsp3_v162,hsp3_v161,hsp3_v157,hsp3_v158,hsp3_v159);
hsp3_v162 = hsp3_v108 - 2;
hsp3_v161 = hsp3_v109 + 12;
hsp3_v154 = 33;
hsp3_v157 = 0;
hsp3_v158 = 1;
hsp3_v159 = 2;
spawn349(hsp3_v154,hsp3_v162,hsp3_v161,hsp3_v157,hsp3_v158,hsp3_v159);
hsp3_v133 = 3;
se(hsp3_v133);
es_kill(hsp3_v74);
en_state[hsp3_v28] = 0;
return;
}

/* Original label_175, unmodified branch/timer values. */
static void hsp3_label_175(void){
hsp3_v160=off346(hsp3_v74,hsp3_v28,hsp3_v108,hsp3_v109);
if ( hsp3_v160 == 1 ) {
return;
}
if ( en_state[hsp3_v28] >= 2 ) {
return;
}
if ( en_param[hsp3_v28] == 0 ) {
es_set(hsp3_v74, hsp3_v108, hsp3_v109, 249);
es_adir(hsp3_v74, 48, 1200);
}
if ( en_param[hsp3_v28] == 1 ) {
es_set(hsp3_v74, hsp3_v108, hsp3_v109, 250);
es_adir(hsp3_v74, 42, 1200);
}
if ( en_param[hsp3_v28] == 2 ) {
es_set(hsp3_v74, hsp3_v108, hsp3_v109, 251);
es_adir(hsp3_v74, 54, 1200);
}
es_type(hsp3_v74, 128);
en_state[hsp3_v28] = 2;
return;
}

/* Original label_176, unmodified branch/timer values. */
static void hsp3_label_176(void){
hsp3_v160=off346(hsp3_v74,hsp3_v28,hsp3_v108,hsp3_v109);
if ( hsp3_v160 == 1 ) {
return;
}
if ( en_hp[hsp3_v28] <= 10 ) {
hsp3_v108 -= 12;
hsp3_label_177();return;
}
if ( en_hp[hsp3_v28] <= 20 ) {
hsp3_v108 -= 10;
hsp3_label_177();return;
}
if ( en_hp[hsp3_v28] <= 30 ) {
hsp3_v108 -= 8;
hsp3_label_177();return;
}
if ( en_hp[hsp3_v28] <= 40 ) {
hsp3_v108 -= 6;
hsp3_label_177();return;
}
if ( en_hp[hsp3_v28] <= 50 ) {
hsp3_v108 -= 4;
hsp3_label_177();return;
}
hsp3_v108 -= 2;
hsp3_label_177();
}

/* Original label_177, unmodified branch/timer values. */
static void hsp3_label_177(void){
hsp3_v27 = 254;
if ( anim8 >= 4 ) {
hsp3_v27 = 255;
}
es_set(hsp3_v74, hsp3_v108, hsp3_v109, hsp3_v27);
es_type(hsp3_v74, 32);
en_state[hsp3_v28]++;
if ( en_state[hsp3_v28] > 104 ) {
en_state[hsp3_v28] = 1;
}
if ( en_state[hsp3_v28] != 32 ) {
return;
}
if ( en_hp[hsp3_v28] < 60 ) {
return;
}
hsp3_v162 = 12;
hsp3_v161 = 12;
bullet352(hsp3_v108,hsp3_v109,hsp3_v162,hsp3_v161);
return;
}

/* Original label_178, unmodified branch/timer values. */
static void hsp3_label_178(void){
if ( en_state[hsp3_v28] == 1 ) {
hsp3_label_179();return;
}
if ( en_state[hsp3_v28] == 2 ) {
hsp3_label_180();return;
}
hsp3_label_181();return;
}

/* Original label_179, unmodified branch/timer values. */
static void hsp3_label_179(void){
hsp3_v27 = 261;
if ( en_param[hsp3_v28] >= 2 && en_param[hsp3_v28] <= 3 ) {
hsp3_v27 = 262;
}
if ( en_param[hsp3_v28] >= 4 && en_param[hsp3_v28] <= 5 ) {
hsp3_v27 = 263;
}
if ( en_param[hsp3_v28] >= 6 && en_param[hsp3_v28] <= 7 ) {
hsp3_v27 = 264;
}
if ( en_param[hsp3_v28] >= 8 ) {
hsp3_v27 = 265;
}
en_param[hsp3_v28]++;
if ( en_param[hsp3_v28] <= 9 ) {
es_set(hsp3_v74, hsp3_v108, hsp3_v109, hsp3_v27);
return;
}
es_set(hsp3_v74, hsp3_v108, hsp3_v109, 266);
es_type(hsp3_v74, 128);
es_aim(hsp3_v74, pl_x, pl_y, 400);
en_state[hsp3_v28] = 2;
en_param[hsp3_v28] = 0;
hsp3_v133 = 3;
se(hsp3_v133);
return;
}

/* Original label_180, unmodified branch/timer values. */
static void hsp3_label_180(void){
if ( hsp3_v108 > 48 && hsp3_v108 < 560 && hsp3_v109 > 48 && hsp3_v109 < 400 ) {
return;
}
if ( boss_mode >= 2 ) {
es_kill(hsp3_v74);
en_state[hsp3_v28] = 0;
return;
}
es_set(hsp3_v74, hsp3_v108, hsp3_v109, 265);
es_type(hsp3_v74, 128);
es_aim(hsp3_v74, pl_x, pl_y, 1000);
en_state[hsp3_v28] = 3;
en_param[hsp3_v28] = 0;
hsp3_v133 = 5;
se(hsp3_v133);
return;
}

/* Original label_181, unmodified branch/timer values. */
static void hsp3_label_181(void){
hsp3_v160=off346(hsp3_v74,hsp3_v28,hsp3_v108,hsp3_v109);
if ( hsp3_v160 == 1 ) {
return;
}
return;
}

/* Original label_285, unmodified branch/timer values. */
static void hsp3_label_285(void){
if ( scroll_sub == 0 ) {
hsp3_v108 -= 16;
}
hsp3_v160=off346(hsp3_v74,hsp3_v28,hsp3_v108,hsp3_v109);
if ( hsp3_v160 == 1 ) {
return;
}
if ( en_param[hsp3_v28] == 0 ) {
hsp3_v27 = 237;
hsp3_v161 = 6;
}
else {
hsp3_v27 = 239;
hsp3_v161 = 18;
}
if ( anim8 >= 4 ) {
hsp3_v27--;
}
es_set(hsp3_v74, hsp3_v108, hsp3_v109, hsp3_v27);
es_type(hsp3_v74, 32);
if ( en_state[hsp3_v28] == 32 ) {
hsp3_v162 = 12;
bullet352(hsp3_v108,hsp3_v109,hsp3_v162,hsp3_v161);
}
en_state[hsp3_v28]++;
if ( en_state[hsp3_v28] > 136 ) {
en_state[hsp3_v28] = 1;
}
return;
}

/* Original label_286, unmodified branch/timer values. */
static void hsp3_label_286(void){
en_state[hsp3_v28]++;
if ( en_state[hsp3_v28] < 14 ) {
hsp3_label_287();return;
}
if ( en_state[hsp3_v28] < 16 ) {
hsp3_label_288();return;
}
if ( en_state[hsp3_v28] < 18 ) {
hsp3_label_289();return;
}
if ( en_state[hsp3_v28] < 20 ) {
hsp3_label_290();return;
}
es_kill(hsp3_v74);
en_state[hsp3_v28] = 0;
return;
}

/* Original label_287, unmodified branch/timer values. */
static void hsp3_label_287(void){
hsp3_v27 = 1000;
if ( anim8 == 1 || anim8 == 3 || anim8 == 5 || anim8 == 7 ) {
hsp3_v27 = 151;
}
es_set(hsp3_v74, hsp3_v108, hsp3_v109, hsp3_v27);
return;
}

/* Original label_288, unmodified branch/timer values. */
static void hsp3_label_288(void){
if ( en_state[hsp3_v28] == 14 ) {
hsp3_v133 = 13;
fx_timer = 8;
se(hsp3_v133);
}
es_set(hsp3_v74, hsp3_v108, hsp3_v109, 152);
es_type(hsp3_v74, 128);
return;
}

/* Original label_289, unmodified branch/timer values. */
static void hsp3_label_289(void){
es_set(hsp3_v74, hsp3_v108, hsp3_v109, 153);
return;
}

/* Original label_290, unmodified branch/timer values. */
static void hsp3_label_290(void){
es_set(hsp3_v74, hsp3_v108, hsp3_v109, 154);
return;
}

/* Original label_291, unmodified branch/timer values. */
static void hsp3_label_291(void){
if ( scroll_sub == 0 ) {
hsp3_v108 -= 16;
}
hsp3_v160=off346(hsp3_v74,hsp3_v28,hsp3_v108,hsp3_v109);
if ( hsp3_v160 == 1 ) {
return;
}
if ( en_state[hsp3_v28] == 13 ) {
hsp3_v27 = (hsp3_v108 - 64) / 16 * 89;
hsp3_v75 = (hsp3_v109 - 64) / 16 * 4;
hsp3_v142 = (scroll_col*89) + hsp3_v27 + hsp3_v75;
stage3_poke_text(hsp3_v142+0,303);
stage3_poke_text(hsp3_v142+4,313);
stage3_poke_text(hsp3_v142+8,323);
hsp3_v142 += 89;
stage3_poke_text(hsp3_v142+0,304);
stage3_poke_text(hsp3_v142+4,314);
stage3_poke_text(hsp3_v142+8,324);
hsp3_v142 += 89;
stage3_poke_text(hsp3_v142+0,305);
stage3_poke_text(hsp3_v142+4,315);
stage3_poke_text(hsp3_v142+8,325);
}
hsp3_v27 = 244;
if ( en_state[hsp3_v28] <= 12 ) {
hsp3_v27 = 243;
}
if ( en_state[hsp3_v28] <= 6 ) {
hsp3_v27 = 242;
}
es_set(hsp3_v74, hsp3_v108, hsp3_v109, hsp3_v27);
if ( hsp3_v27 >= 244 ) {
es_type(hsp3_v74, 32);
}
if ( en_state[hsp3_v28] == 24 ) {
hsp3_v162 = 8;
hsp3_v161 = 8;
stage3_bullet(245,hsp3_v108+hsp3_v162,hsp3_v109+hsp3_v161,0,600,3);
}
en_state[hsp3_v28]++;
if ( en_state[hsp3_v28] > 96 ) {
en_state[hsp3_v28] = 96;
}
return;
}

/* Original label_292, unmodified branch/timer values. */
static void hsp3_label_292(void){
if ( scroll_sub == 0 ) {
hsp3_v108 -= 16;
}
hsp3_v160=off348(hsp3_v74,hsp3_v28,hsp3_v108,hsp3_v109);
if ( hsp3_v160 == 1 ) {
return;
}
if ( scroll_sub == 0 || scroll_sub == 4 ) {
if ( en_param[hsp3_v28] == 0 ) {
hsp3_v109 += 16;
}
if ( en_param[hsp3_v28] == 1 ) {
hsp3_v109 -= 16;
}
}
es_set(hsp3_v74, hsp3_v108, hsp3_v109, 256);
es_type(hsp3_v74, 32);
return;
}

/* Original label_293, unmodified branch/timer values. */
static void hsp3_label_293(void){
hsp3_v160=off346(hsp3_v74,hsp3_v28,hsp3_v108,hsp3_v109);
if ( hsp3_v160 == 1 ) {
return;
}
if ( anim8 == 0 || anim8 == 4 ) {
if ( en_param[hsp3_v28] == 0 ) {
hsp3_v108 -= 16;
}
else {
hsp3_v108 += 16;
}
}
if ( en_state[hsp3_v28] == 10 ) {
hsp3_v161 = hsp3_v109 + 4;
if ( en_param[hsp3_v28] == 0 ) {
hsp3_v162 = hsp3_v108;
}
else {
hsp3_v162 = hsp3_v108 + 8;
}
hsp3_v154 = 31;
hsp3_v157 = 0;
hsp3_v158 = 1;
hsp3_v159 = 0;
spawn349(hsp3_v154,hsp3_v162,hsp3_v161,hsp3_v157,hsp3_v158,hsp3_v159);
hsp3_v133 = 2;
se(hsp3_v133);
}
hsp3_v27 = 257;
if ( en_param[hsp3_v28] != 0 ) {
hsp3_v27 = 258;
}
es_set(hsp3_v74, hsp3_v108, hsp3_v109, hsp3_v27);
es_type(hsp3_v74, 32);
en_state[hsp3_v28]++;
if ( en_state[hsp3_v28] >= 80 ) {
en_state[hsp3_v28] = 1;
}
return;
}

/* Original label_313, unmodified branch/timer values. */
static void hsp3_label_313(void){
if ( scroll_sub == 0 ) {
hsp3_v108 -= 16;
}
hsp3_v160=off346(hsp3_v74,hsp3_v28,hsp3_v108,hsp3_v109);
if ( hsp3_v160 == 1 ) {
return;
}
if ( en_state[hsp3_v28] >= 2 ) {
hsp3_label_314();return;
}
es_set(hsp3_v74, hsp3_v108, hsp3_v109, 226);
es_type(hsp3_v74, 128);
if ( hsp3_v108 <= en_param[hsp3_v28] ) {
en_state[hsp3_v28]++;
}
return;
}

/* Original label_314, unmodified branch/timer values. */
static void hsp3_label_314(void){
if ( en_state[hsp3_v28] > 72 ) {
es_set(hsp3_v74, hsp3_v108, hsp3_v109, 226);
es_type(hsp3_v74, 128);
hsp3_label_315();return;
}
es_set(hsp3_v74, hsp3_v108, hsp3_v109, 227);
es_type(hsp3_v74, 32);
hsp3_label_315();
}

/* Original label_315, unmodified branch/timer values. */
static void hsp3_label_315(void){
en_state[hsp3_v28]++;
if ( en_state[hsp3_v28] >= 96 ) {
en_state[hsp3_v28] = 2;
}
if ( hsp3_v108 <= 128 ) {
return;
}
if ( en_state[hsp3_v28] == 14 || en_state[hsp3_v28] == 22 || en_state[hsp3_v28] == 30 || en_state[hsp3_v28] == 38 ) {
hsp3_label_316();return;
}
return;
}

/* Original label_316, unmodified branch/timer values. */
static void hsp3_label_316(void){
hsp3_v162 = hsp3_v108 + 8;
hsp3_v161 = hsp3_v109;
hsp3_v154 = 28;
hsp3_v157 = 10;
hsp3_v158 = 1;
hsp3_v159 = (random()%5);
spawn349(hsp3_v154,hsp3_v162,hsp3_v161,hsp3_v157,hsp3_v158,hsp3_v159);
hsp3_v133 = 4;
se(hsp3_v133);
return;
}

/* Original label_317, unmodified branch/timer values. */
static void hsp3_label_317(void){
if ( scroll_sub == 0 ) {
hsp3_v108 -= 16;
}
hsp3_v160=off346(hsp3_v74,hsp3_v28,hsp3_v108,hsp3_v109);
if ( hsp3_v160 == 1 ) {
return;
}
if ( en_state[hsp3_v28] >= 2 ) {
hsp3_label_318();return;
}
es_set(hsp3_v74, hsp3_v108, hsp3_v109, 228);
es_type(hsp3_v74, 128);
if ( hsp3_v108 <= en_param[hsp3_v28] ) {
en_state[hsp3_v28]++;
}
return;
}

/* Original label_318, unmodified branch/timer values. */
static void hsp3_label_318(void){
if ( en_state[hsp3_v28] > 72 ) {
es_set(hsp3_v74, hsp3_v108, hsp3_v109, 228);
es_type(hsp3_v74, 128);
hsp3_label_319();return;
}
es_set(hsp3_v74, hsp3_v108, hsp3_v109, 229);
es_type(hsp3_v74, 32);
hsp3_label_319();
}

/* Original label_319, unmodified branch/timer values. */
static void hsp3_label_319(void){
en_state[hsp3_v28]++;
if ( en_state[hsp3_v28] >= 96 ) {
en_state[hsp3_v28] = 2;
}
if ( hsp3_v108 <= 128 ) {
return;
}
if ( en_state[hsp3_v28] == 14 || en_state[hsp3_v28] == 22 || en_state[hsp3_v28] == 30 || en_state[hsp3_v28] == 38 ) {
hsp3_label_320();return;
}
return;
}

/* Original label_320, unmodified branch/timer values. */
static void hsp3_label_320(void){
hsp3_v162 = hsp3_v108 + 8;
hsp3_v161 = hsp3_v109 + 16;
hsp3_v154 = 29;
hsp3_v157 = 10;
hsp3_v158 = 1;
hsp3_v159 = (random()%5);
spawn349(hsp3_v154,hsp3_v162,hsp3_v161,hsp3_v157,hsp3_v158,hsp3_v159);
hsp3_v133 = 4;
se(hsp3_v133);
return;
}

/* Original label_389, unmodified branch/timer values. */
static void hsp3_label_389(void){
if ( en_state[hsp3_v28] >= 4 && en_state[hsp3_v28] <= 7 ) {
hsp3_label_402();
}
if ( en_state[hsp3_v28] == 10 ) {
hsp3_label_401();return;
}
if ( en_state[hsp3_v28] == 9 ) {
hsp3_label_400();return;
}
if ( en_state[hsp3_v28] == 8 ) {
hsp3_label_398();return;
}
if ( en_state[hsp3_v28] == 7 ) {
hsp3_label_395();return;
}
if ( en_state[hsp3_v28] == 6 ) {
hsp3_label_393();return;
}
if ( en_state[hsp3_v28] == 5 ) {
hsp3_label_395();return;
}
if ( en_state[hsp3_v28] == 4 ) {
hsp3_label_393();return;
}
if ( en_state[hsp3_v28] == 3 ) {
hsp3_label_392();return;
}
if ( en_state[hsp3_v28] == 2 ) {
hsp3_label_391();return;
}
if ( en_state[hsp3_v28] == 1 ) {
hsp3_label_390();return;
}
return;
}

/* Original label_390, unmodified branch/timer values. */
static void hsp3_label_390(void){
hsp3_v108 += 16;
if ( hsp3_v108 >= 480 ) {
en_state[hsp3_v28]++;
}
if ( hsp3_v108 == 176 ) {
hsp3_v133 = 6;
se(hsp3_v133);
}
es_set(hsp3_v74, hsp3_v108, hsp3_v109, 180);
es_type(hsp3_v74, 32);
return;
}

/* Original label_391, unmodified branch/timer values. */
static void hsp3_label_391(void){
en_param[hsp3_v28]++;
if ( en_param[hsp3_v28] >= 7 ) {
en_state[hsp3_v28]++;
en_param[hsp3_v28] = 0;
}
es_set(hsp3_v74, hsp3_v108, hsp3_v109, 180);
es_type(hsp3_v74, 32);
return;
}

/* Original label_392, unmodified branch/timer values. */
static void hsp3_label_392(void){
if ( anim8 == 0 || anim8 == 2 || anim8 == 4 || anim8 == 6 ) {
hsp3_v108 -= 16;
if ( hsp3_v108 < 448 ) {
hsp3_v108 = 448;
en_state[hsp3_v28]++;
}
}
es_set(hsp3_v74, hsp3_v108, hsp3_v109, 180);
es_type(hsp3_v74, 32);
return;
}

/* Original label_393, unmodified branch/timer values. */
static void hsp3_label_393(void){
if ( en_param[hsp3_v28] == 0 || en_param[hsp3_v28] == 30 || en_param[hsp3_v28] == 60 || en_param[hsp3_v28] == 90 ) {
hsp3_v162 = 64;
hsp3_v161 = hsp3_v109 + 24;
hsp3_v154 = 115;
hsp3_v157 = 0;
hsp3_v158 = 1;
hsp3_v159 = 0;
spawn349(hsp3_v154,hsp3_v162,hsp3_v161,hsp3_v157,hsp3_v158,hsp3_v159);
hsp3_v162 = 64;
hsp3_v161 = hsp3_v109 + 90;
hsp3_v154 = 115;
hsp3_v157 = 0;
hsp3_v158 = 1;
hsp3_v159 = 0;
spawn349(hsp3_v154,hsp3_v162,hsp3_v161,hsp3_v157,hsp3_v158,hsp3_v159);
}
if ( en_param[hsp3_v28] <= 18 ) {
hsp3_label_394();return;
}
if ( en_param[hsp3_v28] >= 30 && en_param[hsp3_v28] <= 48 ) {
hsp3_label_394();return;
}
if ( en_param[hsp3_v28] >= 60 && en_param[hsp3_v28] <= 78 ) {
hsp3_label_394();return;
}
if ( en_param[hsp3_v28] >= 90 && en_param[hsp3_v28] <= 108 ) {
hsp3_label_394();return;
}
if ( anim8 == 1 || anim8 == 3 || anim8 == 5 || anim8 == 7 ) {
hsp3_label_394();return;
}
if ( hsp3_v106 == 0 ) {
hsp3_v109 -= 16;
if ( hsp3_v109 <= 64 ) {
hsp3_v106 = 1;
hsp3_label_394();return;
}
}
if ( hsp3_v106 == 1 ) {
hsp3_v109 += 16;
if ( hsp3_v109 >= 288 ) {
hsp3_v106 = 0;
}
}
hsp3_label_394();
}

/* Original label_394, unmodified branch/timer values. */
static void hsp3_label_394(void){
es_set(hsp3_v74, hsp3_v108, hsp3_v109, 180);
es_type(hsp3_v74, 32);
en_param[hsp3_v28]++;
if ( en_param[hsp3_v28] > 108 ) {
en_param[hsp3_v28] = 0;
en_state[hsp3_v28]++;
}
return;
}

/* Original label_395, unmodified branch/timer values. */
static void hsp3_label_395(void){
if ( anim8 == 1 || anim8 == 3 || anim8 == 5 || anim8 == 7 ) {
hsp3_label_396();return;
}
if ( hsp3_v106 == 0 ) {
hsp3_v109 -= 16;
if ( hsp3_v109 <= 64 ) {
hsp3_v106 = 1;
hsp3_label_396();return;
}
}
if ( hsp3_v106 == 1 ) {
hsp3_v109 += 16;
if ( hsp3_v109 >= 288 ) {
hsp3_v106 = 0;
}
}
hsp3_label_396();
}

/* Original label_396, unmodified branch/timer values. */
static void hsp3_label_396(void){
es_set(hsp3_v74, hsp3_v108, hsp3_v109, 180);
es_type(hsp3_v74, 32);
if ( en_param[hsp3_v28] >= 120 ) {
hsp3_label_397();return;
}
hsp3_v27 = en_param[hsp3_v28];
hsp3_v75 = hsp3_v27 % 10;
if ( hsp3_v75 != 8 ) {
hsp3_label_397();return;
}
hsp3_v162 = hsp3_v108 + 56;
hsp3_v161 = hsp3_v109 + 56;
hsp3_v154 = 32;
hsp3_v157 = 0;
hsp3_v158 = 1;
hsp3_v159 = 0;
spawn349(hsp3_v154,hsp3_v162,hsp3_v161,hsp3_v157,hsp3_v158,hsp3_v159);
hsp3_v133 = 15;
se(hsp3_v133);
hsp3_label_397();
}

/* Original label_397, unmodified branch/timer values. */
static void hsp3_label_397(void){
en_param[hsp3_v28]++;
if ( en_param[hsp3_v28] >= 150 ) {
en_param[hsp3_v28] = 0;
en_state[hsp3_v28]++;
}
return;
}

/* Original label_398, unmodified branch/timer values. */
static void hsp3_label_398(void){
en_param[hsp3_v28]++;
if ( en_param[hsp3_v28] <= 4 ) {
hsp3_label_399();return;
}
if ( anim8 == 0 || anim8 == 2 || anim8 == 4 || anim8 == 6 ) {
hsp3_v108 += 16;
if ( hsp3_v108 > 480 ) {
hsp3_v108 = 480;
en_state[hsp3_v28]++;
en_param[hsp3_v28] = 0;
}
}
hsp3_label_399();
}

/* Original label_399, unmodified branch/timer values. */
static void hsp3_label_399(void){
es_set(hsp3_v74, hsp3_v108, hsp3_v109, 180);
es_type(hsp3_v74, 32);
return;
}

/* Original label_400, unmodified branch/timer values. */
static void hsp3_label_400(void){
en_param[hsp3_v28]++;
if ( en_param[hsp3_v28] >= 4 ) {
en_state[hsp3_v28]++;
en_param[hsp3_v28] = 0;
}
es_set(hsp3_v74, hsp3_v108, hsp3_v109, 180);
es_type(hsp3_v74, 32);
return;
}

/* Original label_401, unmodified branch/timer values. */
static void hsp3_label_401(void){
hsp3_v108 -= 16;
if ( hsp3_v108 <= 0 ) {
es_kill(hsp3_v74);
en_state[hsp3_v28] = 0;
return;
}
es_set(hsp3_v74, hsp3_v108, hsp3_v109, 180);
es_type(hsp3_v74, 32);
return;
}

/* Original label_402, unmodified branch/timer values. */
static void hsp3_label_402(void){
if ( hsp3_v107 == 8 ) {
hsp3_v162 = 32;
hsp3_v161 = 56;
stage3_bullet(252,hsp3_v108+hsp3_v162,hsp3_v109+hsp3_v161,8,600,4);
}
hsp3_v107++;
if ( hsp3_v107 > 32 ) {
hsp3_v107 = 0;
}
return;
}

/* Original label_472, unmodified branch/timer values. */
static void hsp3_label_472(void){
boss_timer--;
if ( boss_timer <= 0 ) {
en_state[hsp3_v28] = 1000;
hsp3_v133 = 6;
se(hsp3_v133);
return;
}
if ( boss_pat == 0 ) {
hsp3_label_473();return;
}
if ( boss_pat == 1 ) {
hsp3_label_474();return;
}
if ( boss_pat == 2 ) {
hsp3_label_475();return;
}
if ( boss_pat == 3 ) {
hsp3_label_476();return;
}
if ( boss_pat == 4 ) {
hsp3_label_477();return;
}
if ( boss_pat == 5 ) {
hsp3_label_478();return;
}
if ( boss_pat == 6 ) {
hsp3_label_479();return;
}
hsp3_label_480();return;
}

/* Original label_473, unmodified branch/timer values. */
static void hsp3_label_473(void){
boss_pat_t++;
if ( boss_pat_t >= 8 ) {
boss_pat++;
boss_pat_t = 0;
}
hsp3_label_480();return;
}

/* Original label_474, unmodified branch/timer values. */
static void hsp3_label_474(void){
if ( boss_pat_t <= 4 ) {
hsp3_v27 = 490 * 89 + 2 * 4;
hsp3_label_484();
}
if ( boss_pat_t >= 5 && boss_pat_t < 65 ) {
hsp3_v27 = 490 * 89 + 2 * 4;
hsp3_label_485();
}
if ( boss_pat_t >= 65 && boss_pat_t < 70 ) {
hsp3_v27 = 490 * 89 + 2 * 4;
hsp3_label_484();
}
if ( boss_pat_t >= 70 ) {
hsp3_v27 = 490 * 89 + 2 * 4;
hsp3_label_486();
}
boss_pat_t++;
if ( boss_pat_t > 72 ) {
boss_pat++;
boss_pat_t = 0;
}
if ( hsp3_v75 == 0 ) {
hsp3_v108 = 224;
hsp3_v109 = 112;
hsp3_label_481();return;
}
if ( hsp3_v75 == 1 ) {
hsp3_v108 = 224;
hsp3_v109 = 112;
hsp3_label_482();return;
}
hsp3_label_480();return;
}

/* Original label_475, unmodified branch/timer values. */
static void hsp3_label_475(void){
if ( boss_pat_t <= 4 ) {
hsp3_v27 = 502 * 89 + 18 * 4;
hsp3_label_487();
}
if ( boss_pat_t >= 5 && boss_pat_t < 65 ) {
hsp3_v27 = 502 * 89 + 18 * 4;
hsp3_label_488();
}
if ( boss_pat_t >= 65 && boss_pat_t < 70 ) {
hsp3_v27 = 502 * 89 + 18 * 4;
hsp3_label_487();
}
if ( boss_pat_t >= 70 ) {
hsp3_v27 = 502 * 89 + 18 * 4;
hsp3_label_489();
}
boss_pat_t++;
if ( boss_pat_t > 72 ) {
boss_pat++;
boss_pat_t = 0;
}
if ( hsp3_v75 == 0 ) {
hsp3_v108 = 416;
hsp3_v109 = 352;
hsp3_label_481();return;
}
if ( hsp3_v75 == 1 ) {
hsp3_v108 = 416;
hsp3_v109 = 352;
hsp3_label_483();return;
}
hsp3_label_480();return;
}

/* Original label_476, unmodified branch/timer values. */
static void hsp3_label_476(void){
if ( boss_pat_t <= 4 ) {
hsp3_v27 = 486 * 89 + 18 * 4;
hsp3_label_487();
}
if ( boss_pat_t >= 5 && boss_pat_t < 65 ) {
hsp3_v27 = 486 * 89 + 18 * 4;
hsp3_label_488();
}
if ( boss_pat_t >= 65 && boss_pat_t < 70 ) {
hsp3_v27 = 486 * 89 + 18 * 4;
hsp3_label_487();
}
if ( boss_pat_t >= 70 ) {
hsp3_v27 = 486 * 89 + 18 * 4;
hsp3_label_489();
}
boss_pat_t++;
if ( boss_pat_t > 72 ) {
boss_pat++;
boss_pat_t = 0;
}
if ( hsp3_v75 == 0 ) {
hsp3_v108 = 160;
hsp3_v109 = 352;
hsp3_label_481();return;
}
if ( hsp3_v75 == 1 ) {
hsp3_v108 = 160;
hsp3_v109 = 352;
hsp3_label_483();return;
}
hsp3_label_480();return;
}

/* Original label_477, unmodified branch/timer values. */
static void hsp3_label_477(void){
if ( boss_pat_t <= 4 ) {
hsp3_v27 = 498 * 89 + 2 * 4;
hsp3_label_484();
}
if ( boss_pat_t >= 5 && boss_pat_t < 65 ) {
hsp3_v27 = 498 * 89 + 2 * 4;
hsp3_label_485();
}
if ( boss_pat_t >= 65 && boss_pat_t < 70 ) {
hsp3_v27 = 498 * 89 + 2 * 4;
hsp3_label_484();
}
if ( boss_pat_t >= 70 ) {
hsp3_v27 = 498 * 89 + 2 * 4;
hsp3_label_486();
}
boss_pat_t++;
if ( boss_pat_t > 72 ) {
boss_pat++;
boss_pat_t = 0;
}
if ( hsp3_v75 == 0 ) {
hsp3_v108 = 352;
hsp3_v109 = 112;
hsp3_label_481();return;
}
if ( hsp3_v75 == 1 ) {
hsp3_v108 = 352;
hsp3_v109 = 112;
hsp3_label_482();return;
}
hsp3_label_480();return;
}

/* Original label_478, unmodified branch/timer values. */
static void hsp3_label_478(void){
if ( boss_pat_t <= 4 ) {
hsp3_v27 = 482 * 89 + 2 * 4;
hsp3_label_484();
}
if ( boss_pat_t >= 5 && boss_pat_t < 65 ) {
hsp3_v27 = 482 * 89 + 2 * 4;
hsp3_label_485();
}
if ( boss_pat_t >= 65 && boss_pat_t < 70 ) {
hsp3_v27 = 482 * 89 + 2 * 4;
hsp3_label_484();
}
if ( boss_pat_t >= 70 ) {
hsp3_v27 = 482 * 89 + 2 * 4;
hsp3_label_486();
}
boss_pat_t++;
if ( boss_pat_t > 72 ) {
boss_pat++;
boss_pat_t = 0;
}
if ( hsp3_v75 == 0 ) {
hsp3_v108 = 96;
hsp3_v109 = 112;
hsp3_label_481();return;
}
if ( hsp3_v75 == 1 ) {
hsp3_v108 = 96;
hsp3_v109 = 112;
hsp3_label_482();return;
}
hsp3_label_480();return;
}

/* Original label_479, unmodified branch/timer values. */
static void hsp3_label_479(void){
if ( boss_pat_t <= 4 ) {
hsp3_v27 = 494 * 89 + 18 * 4;
hsp3_label_487();
}
if ( boss_pat_t >= 5 && boss_pat_t < 65 ) {
hsp3_v27 = 494 * 89 + 18 * 4;
hsp3_label_488();
}
if ( boss_pat_t >= 65 && boss_pat_t < 70 ) {
hsp3_v27 = 494 * 89 + 18 * 4;
hsp3_label_487();
}
if ( boss_pat_t >= 70 ) {
hsp3_v27 = 494 * 89 + 18 * 4;
hsp3_label_489();
}
boss_pat_t++;
if ( boss_pat_t > 72 ) {
boss_pat = 1;
boss_pat_t = 0;
}
if ( hsp3_v75 == 0 ) {
hsp3_v108 = 288;
hsp3_v109 = 352;
hsp3_label_481();return;
}
if ( hsp3_v75 == 1 ) {
hsp3_v108 = 288;
hsp3_v109 = 352;
hsp3_label_483();return;
}
hsp3_label_480();return;
}

/* Original label_480, unmodified branch/timer values. */
static void hsp3_label_480(void){
es_set(hsp3_v74, 576, 240, 1000);
return;
}

/* Original label_481, unmodified branch/timer values. */
static void hsp3_label_481(void){
es_set(hsp3_v74, hsp3_v108, hsp3_v109, 705);
return;
}

/* Original label_482, unmodified branch/timer values. */
static void hsp3_label_482(void){
es_set(hsp3_v74, hsp3_v108, hsp3_v109, 705);
es_type(hsp3_v74, 32);
if ( boss_pat_t == 10 || boss_pat_t == 18 || boss_pat_t == 26 || boss_pat_t == 34 ) {
hsp3_v162 = hsp3_v108;
hsp3_v161 = hsp3_v109 - 4;
hsp3_v154 = 29;
hsp3_v157 = 10;
hsp3_v158 = 1;
hsp3_v159 = (random()%5);
spawn349(hsp3_v154,hsp3_v162,hsp3_v161,hsp3_v157,hsp3_v158,hsp3_v159);
hsp3_v133 = 4;
se(hsp3_v133);
}
return;
}

/* Original label_483, unmodified branch/timer values. */
static void hsp3_label_483(void){
es_set(hsp3_v74, hsp3_v108, hsp3_v109, 705);
es_type(hsp3_v74, 32);
if ( boss_pat_t == 10 || boss_pat_t == 18 || boss_pat_t == 26 || boss_pat_t == 34 ) {
hsp3_v162 = hsp3_v108;
hsp3_v161 = hsp3_v109 - 12;
hsp3_v154 = 28;
hsp3_v157 = 10;
hsp3_v158 = 1;
hsp3_v159 = (random()%5);
spawn349(hsp3_v154,hsp3_v162,hsp3_v161,hsp3_v157,hsp3_v158,hsp3_v159);
hsp3_v133 = 4;
se(hsp3_v133);
}
return;
}

/* Original label_484, unmodified branch/timer values. */
static void hsp3_label_484(void){
stage3_poke_text(hsp3_v27+0,534);
stage3_poke_text(hsp3_v27+4,544);
hsp3_v27 += 89;
stage3_poke_text(hsp3_v27+0,535);
stage3_poke_text(hsp3_v27+4,545);
hsp3_v27 += 89;
stage3_poke_text(hsp3_v27+0,536);
stage3_poke_text(hsp3_v27+4,546);
hsp3_v27 += 89;
stage3_poke_text(hsp3_v27+0,537);
stage3_poke_text(hsp3_v27+4,547);
hsp3_v75 = 0;
return;
}

/* Original label_485, unmodified branch/timer values. */
static void hsp3_label_485(void){
stage3_poke_text(hsp3_v27+0,554);
stage3_poke_text(hsp3_v27+4,564);
hsp3_v27 += 89;
stage3_poke_text(hsp3_v27+0,555);
stage3_poke_text(hsp3_v27+4,565);
hsp3_v27 += 89;
stage3_poke_text(hsp3_v27+0,556);
stage3_poke_text(hsp3_v27+4,566);
hsp3_v27 += 89;
stage3_poke_text(hsp3_v27+0,557);
stage3_poke_text(hsp3_v27+4,567);
hsp3_v75 = 1;
return;
}

/* Original label_486, unmodified branch/timer values. */
static void hsp3_label_486(void){
stage3_poke_text(hsp3_v27+0,401);
stage3_poke_text(hsp3_v27+4,411);
hsp3_v27 += 89;
stage3_poke_text(hsp3_v27+0,402);
stage3_poke_text(hsp3_v27+4,412);
hsp3_v27 += 89;
stage3_poke_text(hsp3_v27+0,403);
stage3_poke_text(hsp3_v27+4,413);
hsp3_v27 += 89;
stage3_poke_text(hsp3_v27+0,404);
stage3_poke_text(hsp3_v27+4,414);
hsp3_v75 = 2;
return;
}

/* Original label_487, unmodified branch/timer values. */
static void hsp3_label_487(void){
stage3_poke_text(hsp3_v27+0,530);
stage3_poke_text(hsp3_v27+4,540);
hsp3_v27 += 89;
stage3_poke_text(hsp3_v27+0,531);
stage3_poke_text(hsp3_v27+4,541);
hsp3_v27 += 89;
stage3_poke_text(hsp3_v27+0,532);
stage3_poke_text(hsp3_v27+4,542);
hsp3_v27 += 89;
stage3_poke_text(hsp3_v27+0,533);
stage3_poke_text(hsp3_v27+4,543);
hsp3_v75 = 0;
return;
}

/* Original label_488, unmodified branch/timer values. */
static void hsp3_label_488(void){
stage3_poke_text(hsp3_v27+0,550);
stage3_poke_text(hsp3_v27+4,560);
hsp3_v27 += 89;
stage3_poke_text(hsp3_v27+0,551);
stage3_poke_text(hsp3_v27+4,561);
hsp3_v27 += 89;
stage3_poke_text(hsp3_v27+0,552);
stage3_poke_text(hsp3_v27+4,562);
hsp3_v27 += 89;
stage3_poke_text(hsp3_v27+0,553);
stage3_poke_text(hsp3_v27+4,563);
hsp3_v75 = 1;
return;
}

/* Original label_489, unmodified branch/timer values. */
static void hsp3_label_489(void){
stage3_poke_text(hsp3_v27+0,341);
stage3_poke_text(hsp3_v27+4,351);
hsp3_v27 += 89;
stage3_poke_text(hsp3_v27+0,342);
stage3_poke_text(hsp3_v27+4,352);
hsp3_v27 += 89;
stage3_poke_text(hsp3_v27+0,343);
stage3_poke_text(hsp3_v27+4,353);
hsp3_v27 += 89;
stage3_poke_text(hsp3_v27+0,344);
stage3_poke_text(hsp3_v27+4,354);
hsp3_v75 = 2;
return;
}

/* Original label_490, unmodified branch/timer values. */
static void hsp3_label_490(void){
if ( boss_death_t == 0 ) {
hsp3_label_491();
}
hsp3_v154 = 302;
hsp3_v157 = 0;
hsp3_v158 = 1;
hsp3_v159 = 0;
if ( boss_death_t == 20 ) {
hsp3_v162 = 384;
hsp3_v161 = 272;
spawn349(hsp3_v154,hsp3_v162,hsp3_v161,hsp3_v157,hsp3_v158,hsp3_v159);
}
if ( boss_death_t == 24 ) {
hsp3_v162 = 128;
hsp3_v161 = 176;
spawn349(hsp3_v154,hsp3_v162,hsp3_v161,hsp3_v157,hsp3_v158,hsp3_v159);
}
if ( boss_death_t == 28 ) {
hsp3_v162 = 416;
hsp3_v161 = 96;
spawn349(hsp3_v154,hsp3_v162,hsp3_v161,hsp3_v157,hsp3_v158,hsp3_v159);
}
if ( boss_death_t == 32 ) {
hsp3_v162 = 96;
hsp3_v161 = 288;
spawn349(hsp3_v154,hsp3_v162,hsp3_v161,hsp3_v157,hsp3_v158,hsp3_v159);
}
if ( boss_death_t == 36 ) {
hsp3_v162 = 288;
hsp3_v161 = 240;
spawn349(hsp3_v154,hsp3_v162,hsp3_v161,hsp3_v157,hsp3_v158,hsp3_v159);
}
if ( boss_death_t == 40 ) {
hsp3_v162 = 144;
hsp3_v161 = 128;
spawn349(hsp3_v154,hsp3_v162,hsp3_v161,hsp3_v157,hsp3_v158,hsp3_v159);
}
if ( boss_death_t == 44 ) {
hsp3_v162 = 432;
hsp3_v161 = 288;
spawn349(hsp3_v154,hsp3_v162,hsp3_v161,hsp3_v157,hsp3_v158,hsp3_v159);
}
if ( boss_death_t == 48 ) {
hsp3_v162 = 256;
hsp3_v161 = 208;
spawn349(hsp3_v154,hsp3_v162,hsp3_v161,hsp3_v157,hsp3_v158,hsp3_v159);
}
if ( boss_death_t == 52 ) {
hsp3_v162 = 80;
hsp3_v161 = 176;
spawn349(hsp3_v154,hsp3_v162,hsp3_v161,hsp3_v157,hsp3_v158,hsp3_v159);
}
if ( boss_death_t == 56 ) {
hsp3_v162 = 128;
hsp3_v161 = 288;
spawn349(hsp3_v154,hsp3_v162,hsp3_v161,hsp3_v157,hsp3_v158,hsp3_v159);
}
if ( boss_death_t == 60 ) {
hsp3_v162 = 432;
hsp3_v161 = 96;
spawn349(hsp3_v154,hsp3_v162,hsp3_v161,hsp3_v157,hsp3_v158,hsp3_v159);
}
if ( boss_death_t == 64 ) {
hsp3_v162 = 384;
hsp3_v161 = 272;
spawn349(hsp3_v154,hsp3_v162,hsp3_v161,hsp3_v157,hsp3_v158,hsp3_v159);
}
if ( boss_death_t == 128 ) {
stage_clear = 1;
}
boss_death_t++;
return;
}

/* Original label_491, unmodified branch/timer values. */
static void hsp3_label_491(void){
hsp3_v133 = 110;
AUD_stopMusic();
hsp3_v27 = 482 * 89 + 1 * 4;
hsp3_label_492();
hsp3_v27 = 490 * 89 + 1 * 4;
hsp3_label_492();
hsp3_v27 = 498 * 89 + 1 * 4;
hsp3_label_492();
hsp3_v27 = 486 * 89 + 18 * 4;
hsp3_label_493();
hsp3_v27 = 494 * 89 + 18 * 4;
hsp3_label_493();
hsp3_v27 = 502 * 89 + 18 * 4;
hsp3_label_493();
return;
}

/* Original label_492, unmodified branch/timer values. */
static void hsp3_label_492(void){
stage3_poke_text(hsp3_v27+0,774);
stage3_poke_text(hsp3_v27+4,784);
stage3_poke_text(hsp3_v27+8,794);
hsp3_v27 += 89;
stage3_poke_text(hsp3_v27+0,775);
stage3_poke_text(hsp3_v27+4,785);
stage3_poke_text(hsp3_v27+8,795);
hsp3_v27 += 89;
stage3_poke_text(hsp3_v27+0,776);
stage3_poke_text(hsp3_v27+4,786);
stage3_poke_text(hsp3_v27+8,796);
hsp3_v27 += 89;
stage3_poke_text(hsp3_v27+0,777);
stage3_poke_text(hsp3_v27+4,787);
stage3_poke_text(hsp3_v27+8,797);
hsp3_v75 = 2;
return;
}

/* Original label_493, unmodified branch/timer values. */
static void hsp3_label_493(void){
stage3_poke_text(hsp3_v27+0,770);
stage3_poke_text(hsp3_v27+4,780);
stage3_poke_text(hsp3_v27+8,790);
hsp3_v27 += 89;
stage3_poke_text(hsp3_v27+0,771);
stage3_poke_text(hsp3_v27+4,781);
stage3_poke_text(hsp3_v27+8,791);
hsp3_v27 += 89;
stage3_poke_text(hsp3_v27+0,772);
stage3_poke_text(hsp3_v27+4,782);
stage3_poke_text(hsp3_v27+8,792);
hsp3_v27 += 89;
stage3_poke_text(hsp3_v27+0,773);
stage3_poke_text(hsp3_v27+4,783);
stage3_poke_text(hsp3_v27+8,793);
hsp3_v75 = 0;
return;
}

/* Original label_616, unmodified branch/timer values. */
static void hsp3_label_616(void){
hsp3_v155 = hebi_x[37];
hsp3_v156 = hebi_y[37];
es_set(120, hsp3_v155, hsp3_v156, 1000);
en_state[20] = 1;
en_type[20] = 26;
en_score[20] = 100;
en_hp[20] = 9999;
en_param[20] = 37;
hsp3_v155 = hebi_x[30];
hsp3_v156 = hebi_y[30];
es_set(121, hsp3_v155, hsp3_v156, 1000);
en_state[21] = 1;
en_type[21] = 27;
en_score[21] = 100;
en_hp[21] = 9999;
en_param[21] = 30;
hsp3_v155 = hebi_x[24];
hsp3_v156 = hebi_y[24];
es_set(122, hsp3_v155, hsp3_v156, 1000);
en_state[22] = 1;
en_type[22] = 27;
en_score[22] = 100;
en_hp[22] = 9999;
en_param[22] = 24;
hsp3_v155 = hebi_x[18];
hsp3_v156 = hebi_y[18];
es_set(123, hsp3_v155, hsp3_v156, 1000);
en_state[23] = 1;
en_type[23] = 27;
en_score[23] = 100;
en_hp[23] = 9999;
en_param[23] = 18;
hsp3_v155 = hebi_x[12];
hsp3_v156 = hebi_y[12];
es_set(124, hsp3_v155, hsp3_v156, 1000);
en_state[24] = 1;
en_type[24] = 27;
en_score[24] = 100;
en_hp[24] = 9999;
en_param[24] = 12;
hsp3_v155 = hebi_x[6];
hsp3_v156 = hebi_y[6];
es_set(125, hsp3_v155, hsp3_v156, 1000);
en_state[25] = 1;
en_type[25] = 27;
en_score[25] = 100;
en_hp[25] = 9999;
en_param[25] = 6;
hsp3_v155 = hebi_x[0];
hsp3_v156 = hebi_y[0];
es_set(126, hsp3_v155, hsp3_v156, 1000);
en_state[26] = 1;
en_type[26] = 27;
en_score[26] = 100;
en_hp[26] = 9999;
en_param[26] = 0;
return;
}

/* Original label_617, unmodified branch/timer values. */
static void hsp3_label_617(void){
hsp3_v74 = hsp3_v174;
hsp3_v27 = boss_timer % 120;
if ( hsp3_v27 == 90 ) {
hsp3_label_618();
}
if ( hsp3_v27 == 40 ) {
hsp3_label_619();
}
if ( hsp3_v27 == 80 || hsp3_v27 == 60 ) {
hsp3_label_620();
}
return;
}

/* Original label_618, unmodified branch/timer values. */
static void hsp3_label_618(void){
hsp3_v74 = 505 * 89 + 11 * 4;
stage3_poke_text(hsp3_v74+0,602);
stage3_poke_text(hsp3_v74+4,612);
hsp3_v74 += 89;
stage3_poke_text(hsp3_v74+0,603);
stage3_poke_text(hsp3_v74+4,613);
stage3_poke_text(hsp3_v74+8,623);
stage3_poke_text(hsp3_v74+12,633);
stage3_poke_text(hsp3_v74+16,643);
hsp3_v74 += 89;
stage3_poke_text(hsp3_v74+0,604);
stage3_poke_text(hsp3_v74+4,614);
stage3_poke_text(hsp3_v74+8,624);
stage3_poke_text(hsp3_v74+12,634);
stage3_poke_text(hsp3_v74+16,644);
stage3_poke_text(hsp3_v74+20,654);
stage3_poke_text(hsp3_v74+24,664);
hsp3_v74 += 89;
stage3_poke_text(hsp3_v74+0,605);
stage3_poke_text(hsp3_v74+4,615);
stage3_poke_text(hsp3_v74+8,625);
stage3_poke_text(hsp3_v74+12,635);
stage3_poke_text(hsp3_v74+16,645);
stage3_poke_text(hsp3_v74+20,655);
stage3_poke_text(hsp3_v74+24,665);
stage3_poke_text(hsp3_v74+28,675);
hsp3_v74 += 89;
stage3_poke_text(hsp3_v74+0,606);
stage3_poke_text(hsp3_v74+4,616);
stage3_poke_text(hsp3_v74+8,626);
stage3_poke_text(hsp3_v74+12,636);
stage3_poke_text(hsp3_v74+16,646);
stage3_poke_text(hsp3_v74+20,656);
stage3_poke_text(hsp3_v74+24,666);
stage3_poke_text(hsp3_v74+28,676);
hsp3_v74 += 89;
stage3_poke_text(hsp3_v74+0,607);
stage3_poke_text(hsp3_v74+4,617);
stage3_poke_text(hsp3_v74+8,627);
stage3_poke_text(hsp3_v74+12,637);
stage3_poke_text(hsp3_v74+16,647);
stage3_poke_text(hsp3_v74+20,657);
stage3_poke_text(hsp3_v74+24,667);
stage3_poke_text(hsp3_v74+28,677);
hsp3_v74 += 89;
stage3_poke_text(hsp3_v74+0,608);
stage3_poke_text(hsp3_v74+4,618);
stage3_poke_text(hsp3_v74+8,628);
stage3_poke_text(hsp3_v74+12,638);
stage3_poke_text(hsp3_v74+16,648);
stage3_poke_text(hsp3_v74+20,658);
stage3_poke_text(hsp3_v74+24,668);
stage3_poke_text(hsp3_v74+28,678);
stage3_poke_text(hsp3_v74+32,688);
hsp3_v74 += 89;
stage3_poke_text(hsp3_v74+0,609);
stage3_poke_text(hsp3_v74+4,619);
stage3_poke_text(hsp3_v74+8,629);
stage3_poke_text(hsp3_v74+12,639);
stage3_poke_text(hsp3_v74+16,649);
stage3_poke_text(hsp3_v74+20,659);
stage3_poke_text(hsp3_v74+24,669);
stage3_poke_text(hsp3_v74+28,679);
stage3_poke_text(hsp3_v74+32,689);
return;
}

/* Original label_619, unmodified branch/timer values. */
static void hsp3_label_619(void){
hsp3_v74 = 505 * 89 + 11 * 4;
stage3_poke_text(hsp3_v74+0,692);
stage3_poke_text(hsp3_v74+4,702);
hsp3_v74 += 89;
stage3_poke_text(hsp3_v74+0,693);
stage3_poke_text(hsp3_v74+4,703);
stage3_poke_text(hsp3_v74+8,713);
stage3_poke_text(hsp3_v74+12,723);
stage3_poke_text(hsp3_v74+16,733);
hsp3_v74 += 89;
stage3_poke_text(hsp3_v74+0,694);
stage3_poke_text(hsp3_v74+4,704);
stage3_poke_text(hsp3_v74+8,714);
stage3_poke_text(hsp3_v74+12,724);
stage3_poke_text(hsp3_v74+16,734);
stage3_poke_text(hsp3_v74+20,744);
stage3_poke_text(hsp3_v74+24,754);
hsp3_v74 += 89;
stage3_poke_text(hsp3_v74+0,695);
stage3_poke_text(hsp3_v74+4,705);
stage3_poke_text(hsp3_v74+8,715);
stage3_poke_text(hsp3_v74+12,725);
stage3_poke_text(hsp3_v74+16,735);
stage3_poke_text(hsp3_v74+20,745);
stage3_poke_text(hsp3_v74+24,755);
stage3_poke_text(hsp3_v74+28,765);
hsp3_v74 += 89;
stage3_poke_text(hsp3_v74+0,696);
stage3_poke_text(hsp3_v74+4,706);
stage3_poke_text(hsp3_v74+8,716);
stage3_poke_text(hsp3_v74+12,726);
stage3_poke_text(hsp3_v74+16,736);
stage3_poke_text(hsp3_v74+20,746);
stage3_poke_text(hsp3_v74+24,756);
stage3_poke_text(hsp3_v74+28,766);
hsp3_v74 += 89;
stage3_poke_text(hsp3_v74+0,697);
stage3_poke_text(hsp3_v74+4,707);
stage3_poke_text(hsp3_v74+8,717);
stage3_poke_text(hsp3_v74+12,727);
stage3_poke_text(hsp3_v74+16,737);
stage3_poke_text(hsp3_v74+20,747);
stage3_poke_text(hsp3_v74+24,757);
stage3_poke_text(hsp3_v74+28,767);
hsp3_v74 += 89;
stage3_poke_text(hsp3_v74+0,698);
stage3_poke_text(hsp3_v74+4,708);
stage3_poke_text(hsp3_v74+8,718);
stage3_poke_text(hsp3_v74+12,728);
stage3_poke_text(hsp3_v74+16,738);
stage3_poke_text(hsp3_v74+20,748);
stage3_poke_text(hsp3_v74+24,758);
stage3_poke_text(hsp3_v74+28,768);
stage3_poke_text(hsp3_v74+32,778);
hsp3_v74 += 89;
stage3_poke_text(hsp3_v74+0,699);
stage3_poke_text(hsp3_v74+4,709);
stage3_poke_text(hsp3_v74+8,719);
stage3_poke_text(hsp3_v74+12,729);
stage3_poke_text(hsp3_v74+16,739);
stage3_poke_text(hsp3_v74+20,749);
stage3_poke_text(hsp3_v74+24,759);
stage3_poke_text(hsp3_v74+28,769);
stage3_poke_text(hsp3_v74+32,779);
return;
}

/* Original label_620, unmodified branch/timer values. */
static void hsp3_label_620(void){
hsp3_v154 = 35;
hsp3_v157 = 100;
hsp3_v158 = 1;
hsp3_v159 = 0;
hsp3_v162 = 484;
hsp3_v161 = 268;
spawn349(hsp3_v154,hsp3_v162,hsp3_v161,hsp3_v157,hsp3_v158,hsp3_v159);
return;
}
