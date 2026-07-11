	.cpu cortex-a7
	.arch armv7-a
	.arch_extension virt
	.arch_extension idiv
	.arch_extension sec
	.arch_extension mp
	.fpu neon
	.eabi_attribute 28, 1	@ Tag_ABI_VFP_args
	.eabi_attribute 20, 1	@ Tag_ABI_FP_denormal
	.eabi_attribute 21, 1	@ Tag_ABI_FP_exceptions
	.eabi_attribute 23, 3	@ Tag_ABI_FP_number_model
	.eabi_attribute 24, 1	@ Tag_ABI_align8_needed
	.eabi_attribute 25, 1	@ Tag_ABI_align8_preserved
	.eabi_attribute 26, 2	@ Tag_ABI_enum_size
	.eabi_attribute 30, 2	@ Tag_ABI_optimization_goals
	.eabi_attribute 34, 1	@ Tag_CPU_unaligned_access
	.eabi_attribute 18, 4	@ Tag_ABI_PCS_wchar_t
	.file	"baseline.c"
@ GNU C17 (Arm GNU Toolchain 14.2.Rel1 (Build arm-14.52)) version 14.2.1 20241119 (arm-none-linux-gnueabihf)
@	compiled by GNU C version 9.2.1 20191120 (Red Hat 9.2.1-2), GMP version 6.2.1, MPFR version 3.1.6, MPC version 1.0.3, isl version isl-0.15-1-g835ea3a-GMP

@ GGC heuristics: --param ggc-min-expand=100 --param ggc-min-heapsize=131072
@ options passed: -mcpu=cortex-a7 -mfloat-abi=hard -mfpu=neon -mtls-dialect=gnu -mthumb -march=armv7ve+neon -O2
	.text
	.align	1
	.p2align 2,,3
	.global	highpass_bessel
	.syntax unified
	.thumb
	.thumb_func
	.type	highpass_bessel, %function
highpass_bessel:
	@ args = 0, pretend = 0, frame = 0
	@ frame_needed = 0, uses_anonymous_args = 0
	@ link register save eliminated.
	movw	r3, #:lower16:.LANCHOR0	@ ivtmp.26,
	add	r2, r0, #64	@ _58, ivtmp.27,
	movt	r3, #:upper16:.LANCHOR0	@ ivtmp.26,
.L2:
@ baseline.c:32:         double a0 = sos_hp[i][3], a1 = sos_hp[i][4], a2 = sos_hp[i][5];
	vldr.64	d17, [r3, #24]	@ a0, MEM[(double *)_69 + 24B]
@ baseline.c:35:         double w = y - (a1/a0)*state_hp[i][0] - (a2/a0)*state_hp[i][1];
	vldr.64	d18, [r3, #32]	@ MEM[(double *)_69 + 32B], MEM[(double *)_69 + 32B]
@ baseline.c:35:         double w = y - (a1/a0)*state_hp[i][0] - (a2/a0)*state_hp[i][1];
	vldr.64	d16, [r3, #40]	@ MEM[(double *)_69 + 40B], MEM[(double *)_69 + 40B]
@ baseline.c:35:         double w = y - (a1/a0)*state_hp[i][0] - (a2/a0)*state_hp[i][1];
	vdiv.f64	d23, d18, d17	@ _1, MEM[(double *)_69 + 32B], a0
@ baseline.c:40:         state_hp[i][0] = w;
	mov	r1, r0	@ tmp166, ivtmp.27
@ baseline.c:36:         double y_out = (b0/a0)*w + (b1/a0)*state_hp[i][0] + (b2/a0)*state_hp[i][1];
	vldr.64	d19, [r3, #8]	@ MEM[(double *)_69 + 8B], MEM[(double *)_69 + 8B]
@ baseline.c:36:         double y_out = (b0/a0)*w + (b1/a0)*state_hp[i][0] + (b2/a0)*state_hp[i][1];
	vldr.64	d18, [r3]	@ MEM[(double *)_69], MEM[(double *)_69]
@ baseline.c:36:         double y_out = (b0/a0)*w + (b1/a0)*state_hp[i][0] + (b2/a0)*state_hp[i][1];
	vldr.64	d24, [r3, #16]	@ MEM[(double *)_69 + 16B], MEM[(double *)_69 + 16B]
@ baseline.c:40:         state_hp[i][0] = w;
	adds	r0, r0, #16	@ ivtmp.27, ivtmp.27,
@ baseline.c:30:     for (int i = 0; i < 4; i++) {
	adds	r3, r3, #48	@ ivtmp.26, ivtmp.26,
@ baseline.c:35:         double w = y - (a1/a0)*state_hp[i][0] - (a2/a0)*state_hp[i][1];
	vdiv.f64	d22, d16, d17	@ _8, MEM[(double *)_69 + 40B], a0
@ baseline.c:36:         double y_out = (b0/a0)*w + (b1/a0)*state_hp[i][0] + (b2/a0)*state_hp[i][1];
	vdiv.f64	d16, d19, d17	@ _13, MEM[(double *)_69 + 8B], a0
@ baseline.c:35:         double w = y - (a1/a0)*state_hp[i][0] - (a2/a0)*state_hp[i][1];
	vldr.64	d19, [r0, #-8]	@ _9, MEM[(double *)_63 + 8B]
@ baseline.c:36:         double y_out = (b0/a0)*w + (b1/a0)*state_hp[i][0] + (b2/a0)*state_hp[i][1];
	vdiv.f64	d21, d18, d17	@ _11, MEM[(double *)_69], a0
@ baseline.c:35:         double w = y - (a1/a0)*state_hp[i][0] - (a2/a0)*state_hp[i][1];
	vldr.64	d18, [r0, #-16]	@ _5, MEM[(double *)_63]
@ baseline.c:35:         double w = y - (a1/a0)*state_hp[i][0] - (a2/a0)*state_hp[i][1];
	vmls.f64	d0, d23, d18	@ _7, _1, _5
@ baseline.c:39:         state_hp[i][1] = state_hp[i][0];
	vstr.64	d18, [r0, #-8]	@ _5, MEM[(double *)_63 + 8B]
@ baseline.c:30:     for (int i = 0; i < 4; i++) {
	cmp	r2, r0	@ _58, ivtmp.27
@ baseline.c:36:         double y_out = (b0/a0)*w + (b1/a0)*state_hp[i][0] + (b2/a0)*state_hp[i][1];
	vmul.f64	d16, d16, d18	@ _14, _13, _5
@ baseline.c:35:         double w = y - (a1/a0)*state_hp[i][0] - (a2/a0)*state_hp[i][1];
	vmls.f64	d0, d22, d19	@ w, _8, _9
@ baseline.c:40:         state_hp[i][0] = w;
	vstr.64	d0, [r1]	@ w, MEM[(double *)_63]
@ baseline.c:36:         double y_out = (b0/a0)*w + (b1/a0)*state_hp[i][0] + (b2/a0)*state_hp[i][1];
	vdiv.f64	d20, d24, d17	@ _16, MEM[(double *)_69 + 16B], a0
@ baseline.c:36:         double y_out = (b0/a0)*w + (b1/a0)*state_hp[i][0] + (b2/a0)*state_hp[i][1];
	vmla.f64	d16, d21, d0	@ _15, _11, w
@ baseline.c:36:         double y_out = (b0/a0)*w + (b1/a0)*state_hp[i][0] + (b2/a0)*state_hp[i][1];
	vmla.f64	d16, d20, d19	@ _15, _16, _9
	vmov.f64	d0, d16	@ x, _15
@ baseline.c:30:     for (int i = 0; i < 4; i++) {
	bne	.L2		@,
@ baseline.c:46: }
	bx	lr	@
	.size	highpass_bessel, .-highpass_bessel
	.align	1
	.p2align 2,,3
	.global	lowpass_bessel
	.syntax unified
	.thumb
	.thumb_func
	.type	lowpass_bessel, %function
lowpass_bessel:
	@ args = 0, pretend = 0, frame = 0
	@ frame_needed = 0, uses_anonymous_args = 0
	@ link register save eliminated.
	ldr	r3, .L8	@ ivtmp.38,
	add	r2, r0, #64	@ _58, ivtmp.39,
.L6:
@ baseline.c:55:         double a0 = sos_lp[i][3], a1 = sos_lp[i][4], a2 = sos_lp[i][5];
	vldr.64	d17, [r3, #24]	@ a0, MEM[(double *)_69 + 24B]
@ baseline.c:58:         double w = y - (a1/a0)*state_lp[i][0] - (a2/a0)*state_lp[i][1];
	vldr.64	d18, [r3, #32]	@ MEM[(double *)_69 + 32B], MEM[(double *)_69 + 32B]
@ baseline.c:58:         double w = y - (a1/a0)*state_lp[i][0] - (a2/a0)*state_lp[i][1];
	vldr.64	d16, [r3, #40]	@ MEM[(double *)_69 + 40B], MEM[(double *)_69 + 40B]
@ baseline.c:58:         double w = y - (a1/a0)*state_lp[i][0] - (a2/a0)*state_lp[i][1];
	vdiv.f64	d23, d18, d17	@ _1, MEM[(double *)_69 + 32B], a0
@ baseline.c:63:         state_lp[i][0] = w;
	mov	r1, r0	@ tmp166, ivtmp.39
@ baseline.c:59:         double y_out = (b0/a0)*w + (b1/a0)*state_lp[i][0] + (b2/a0)*state_lp[i][1];
	vldr.64	d19, [r3, #8]	@ MEM[(double *)_69 + 8B], MEM[(double *)_69 + 8B]
@ baseline.c:59:         double y_out = (b0/a0)*w + (b1/a0)*state_lp[i][0] + (b2/a0)*state_lp[i][1];
	vldr.64	d18, [r3]	@ MEM[(double *)_69], MEM[(double *)_69]
@ baseline.c:59:         double y_out = (b0/a0)*w + (b1/a0)*state_lp[i][0] + (b2/a0)*state_lp[i][1];
	vldr.64	d24, [r3, #16]	@ MEM[(double *)_69 + 16B], MEM[(double *)_69 + 16B]
@ baseline.c:63:         state_lp[i][0] = w;
	adds	r0, r0, #16	@ ivtmp.39, ivtmp.39,
@ baseline.c:53:     for (int i = 0; i < 4; i++) {
	adds	r3, r3, #48	@ ivtmp.38, ivtmp.38,
@ baseline.c:58:         double w = y - (a1/a0)*state_lp[i][0] - (a2/a0)*state_lp[i][1];
	vdiv.f64	d22, d16, d17	@ _8, MEM[(double *)_69 + 40B], a0
@ baseline.c:59:         double y_out = (b0/a0)*w + (b1/a0)*state_lp[i][0] + (b2/a0)*state_lp[i][1];
	vdiv.f64	d16, d19, d17	@ _13, MEM[(double *)_69 + 8B], a0
@ baseline.c:58:         double w = y - (a1/a0)*state_lp[i][0] - (a2/a0)*state_lp[i][1];
	vldr.64	d19, [r0, #-8]	@ _9, MEM[(double *)_63 + 8B]
@ baseline.c:59:         double y_out = (b0/a0)*w + (b1/a0)*state_lp[i][0] + (b2/a0)*state_lp[i][1];
	vdiv.f64	d21, d18, d17	@ _11, MEM[(double *)_69], a0
@ baseline.c:58:         double w = y - (a1/a0)*state_lp[i][0] - (a2/a0)*state_lp[i][1];
	vldr.64	d18, [r0, #-16]	@ _5, MEM[(double *)_63]
@ baseline.c:58:         double w = y - (a1/a0)*state_lp[i][0] - (a2/a0)*state_lp[i][1];
	vmls.f64	d0, d23, d18	@ _7, _1, _5
@ baseline.c:62:         state_lp[i][1] = state_lp[i][0];
	vstr.64	d18, [r0, #-8]	@ _5, MEM[(double *)_63 + 8B]
@ baseline.c:53:     for (int i = 0; i < 4; i++) {
	cmp	r2, r0	@ _58, ivtmp.39
@ baseline.c:59:         double y_out = (b0/a0)*w + (b1/a0)*state_lp[i][0] + (b2/a0)*state_lp[i][1];
	vmul.f64	d16, d16, d18	@ _14, _13, _5
@ baseline.c:58:         double w = y - (a1/a0)*state_lp[i][0] - (a2/a0)*state_lp[i][1];
	vmls.f64	d0, d22, d19	@ w, _8, _9
@ baseline.c:63:         state_lp[i][0] = w;
	vstr.64	d0, [r1]	@ w, MEM[(double *)_63]
@ baseline.c:59:         double y_out = (b0/a0)*w + (b1/a0)*state_lp[i][0] + (b2/a0)*state_lp[i][1];
	vdiv.f64	d20, d24, d17	@ _16, MEM[(double *)_69 + 16B], a0
@ baseline.c:59:         double y_out = (b0/a0)*w + (b1/a0)*state_lp[i][0] + (b2/a0)*state_lp[i][1];
	vmla.f64	d16, d21, d0	@ _15, _11, w
@ baseline.c:59:         double y_out = (b0/a0)*w + (b1/a0)*state_lp[i][0] + (b2/a0)*state_lp[i][1];
	vmla.f64	d16, d20, d19	@ _15, _16, _9
	vmov.f64	d0, d16	@ x, _15
@ baseline.c:53:     for (int i = 0; i < 4; i++) {
	bne	.L6		@,
@ baseline.c:69: }
	bx	lr	@
.L9:
	.align	2
.L8:
	.word	.LANCHOR0+192
	.size	lowpass_bessel, .-lowpass_bessel
	.section	.rodata.str1.4,"aMS",%progbits,1
	.align	2
.LC0:
	.ascii	"%.10e\012\000"
	.section	.text.startup,"ax",%progbits
	.align	1
	.p2align 2,,3
	.global	main
	.syntax unified
	.thumb
	.thumb_func
	.type	main, %function
main:
	@ args = 0, pretend = 0, frame = 128
	@ frame_needed = 0, uses_anonymous_args = 0
@ baseline.c:73:     double state_hp[4][2] = {0};
	vmov.i32	q8, #0  @ v16qi	@ tmp120,
@ baseline.c:72: {
	push	{r4, r5, lr}	@
@ baseline.c:83:         printf("%.10e\n", y);
	movw	r5, #:lower16:.LC0	@ tmp141,
@ baseline.c:72: {
	vpush.64	{d8}	@
@ baseline.c:78:         double x = (n == 0) ? 1.0 : 0.0;   // Impulse at n=0
	vmov.f64	d0, #1.0e+0	@ iftmp.14_2,
@ baseline.c:72: {
	sub	sp, sp, #132	@,,
@ baseline.c:83:         printf("%.10e\n", y);
	movt	r5, #:upper16:.LC0	@ tmp141,
@ baseline.c:74:     double state_lp[4][2] = {0};
	add	r3, sp, #64	@ tmp145,,
@ baseline.c:78:         double x = (n == 0) ? 1.0 : 0.0;   // Impulse at n=0
	vmov.i64	d8, #0	@ float	@ iftmp.14_2
@ baseline.c:73:     double state_hp[4][2] = {0};
	vst1.8	{q8}, [sp:64]	@ tmp120, state_hp
@ baseline.c:74:     double state_lp[4][2] = {0};
	vst1.8	{q8}, [r3:64]	@ tmp120, state_lp
@ baseline.c:73:     double state_hp[4][2] = {0};
	vstr	d16, [sp, #16]	@, state_hp
	vstr	d16, [sp, #24]	@, state_hp
	vstr	d16, [sp, #32]	@, state_hp
	vstr	d16, [sp, #40]	@, state_hp
	vstr	d16, [sp, #48]	@, state_hp
	vstr	d16, [sp, #56]	@, state_hp
@ baseline.c:74:     double state_lp[4][2] = {0};
	vstr	d16, [sp, #80]	@, state_lp
	vstr	d16, [sp, #88]	@, state_lp
	vstr	d16, [sp, #96]	@, state_lp
	vstr	d16, [sp, #104]	@, state_lp
	vstr	d16, [sp, #112]	@, state_lp
	vstr	d16, [sp, #120]	@, state_lp
	movs	r4, #0	@ n,
.L11:
@ baseline.c:80:         double y_hp = highpass_bessel(x, state_hp);
	mov	r0, sp	@,
@ baseline.c:77:     for (int n = 0; n < 1000; n++) {
	adds	r4, r4, #1	@ n, n,
@ baseline.c:80:         double y_hp = highpass_bessel(x, state_hp);
	bl	highpass_bessel		@
@ baseline.c:81:         double y    = lowpass_bessel(y_hp, state_lp);
	add	r0, sp, #64	@ tmp146,,
	bl	lowpass_bessel		@
	vmov	r2, r3, d0	@ tmp143,
@ baseline.c:83:         printf("%.10e\n", y);
	mov	r0, r5	@, tmp141
	bl	printf		@
@ baseline.c:78:         double x = (n == 0) ? 1.0 : 0.0;   // Impulse at n=0
	vmov.f64	d0, d8	@ iftmp.14_2, iftmp.14_2
@ baseline.c:77:     for (int n = 0; n < 1000; n++) {
	cmp	r4, #1000	@ n,
	bne	.L11		@,
@ baseline.c:87: }
	movs	r0, #0	@,
	add	sp, sp, #132	@,,
	@ sp needed	@
	vldm	sp!, {d8}	@
	pop	{r4, r5, pc}	@
	.size	main, .-main
	.global	sos_lp
	.global	sos_hp
	.data
	.align	3
	.set	.LANCHOR0,. + 0
	.type	sos_hp, %object
	.size	sos_hp, 192
sos_hp:
	.word	-1445239418
	.word	1057967299
	.word	-801751142
	.word	-1088472253
	.word	-187777657
	.word	1057958339
	.word	0
	.word	1072693248
	.word	1144063839
	.word	-1074818292
	.word	1899736190
	.word	1070569364
	.word	0
	.word	1072693248
	.word	2063101628
	.word	-1073737654
	.word	1932226759
	.word	1072701609
	.word	0
	.word	1072693248
	.word	400233228
	.word	-1074741841
	.word	118162316
	.word	1070823698
	.word	0
	.word	1072693248
	.word	1303152176
	.word	-1073740825
	.word	-353284081
	.word	1072695266
	.word	0
	.word	1072693248
	.word	-930373754
	.word	-1074603608
	.word	-190083570
	.word	1071350919
	.word	0
	.word	1072693248
	.word	2089951702
	.word	-1073747584
	.word	727232384
	.word	1072681769
	.word	0
	.word	1072693248
	.word	-1211112058
	.word	-1074353403
	.word	-254926169
	.word	1071965066
	.type	sos_lp, %object
	.size	sos_lp, 192
sos_lp:
	.word	0
	.word	1072693248
	.word	1146614706
	.word	1073718564
	.word	-2019752283
	.word	1072646728
	.word	0
	.word	1072693248
	.word	-1026088440
	.word	-1075222986
	.word	1618177651
	.word	1069855682
	.word	0
	.word	1072693248
	.word	-765260093
	.word	1073763295
	.word	-1045635558
	.word	1072737019
	.word	0
	.word	1072693248
	.word	915978948
	.word	-1075207807
	.word	633428649
	.word	1070182838
	.word	0
	.word	1072693248
	.word	-1327649295
	.word	1073746764
	.word	-1538788513
	.word	1072703663
	.word	0
	.word	1072693248
	.word	12356312
	.word	-1075178615
	.word	-1994041303
	.word	1070778380
	.word	0
	.word	1072693248
	.word	-1255763225
	.word	1073712258
	.word	1385718903
	.word	1072635160
	.word	0
	.word	1072693248
	.word	-924497964
	.word	-1075144712
	.word	-1367878227
	.word	1071618186
	.ident	"GCC: (Arm GNU Toolchain 14.2.Rel1 (Build arm-14.52)) 14.2.1 20241119"
	.section	.note.GNU-stack,"",%progbits
