	.cpu cortex-a7
	.arch armv7-a
	.arch_extension virt
	.arch_extension idiv
	.arch_extension sec
	.arch_extension mp
	.fpu neon
	.eabi_attribute 28, 1
	.eabi_attribute 20, 1
	.eabi_attribute 21, 1
	.eabi_attribute 23, 3
	.eabi_attribute 24, 1
	.eabi_attribute 25, 1
	.eabi_attribute 26, 2
	.eabi_attribute 30, 2
	.eabi_attribute 34, 1
	.eabi_attribute 18, 4
	.file	"FIR_opt3_padded.c"
	.text
	.align	2
	.global	filter_init
	.syntax unified
	.arm
	.type	filter_init, %function
filter_init:
	@ args = 0, pretend = 0, frame = 0
	@ frame_needed = 0, uses_anonymous_args = 0
	push	{r4, r5, r6, r7, r8, lr}
	mov	r8, r1
	vpush.64	{d8, d9, d10, d11, d12, d13, d14}
	vldr.64	d11, .L6
	vldr.64	d10, .L6+8
	vldr.64	d9, .L6+16
	vldr.64	d8, .L6+24
	vmov.f64	d14, #2.5e-1
	mov	r5, r0
	mov	r6, r8
	mov	r4, #1
	mov	r7, #0
	mov	r2, #124
	mov	r1, #0
	bl	memset
	strh	r7, [r5, #124]!	@ movhi
	strh	r7, [r8]	@ movhi
.L2:
	vmov	s15, r4	@ int
	add	r4, r4, #1
	vcvt.f64.s32	d16, s15
	vdiv.f64	d13, d16, d11
	vmul.f64	d0, d13, d10
	bl	sin
	vmov.f64	d12, d0
	vmul.f64	d0, d13, d9
	bl	sin
	cmp	r4, #128
	vmul.f64	d0, d0, d14
	vmla.f64	d0, d12, d14
	vmul.f64	d0, d0, d8
	vcvt.s32.f64	s0, d0
	vmov	r3, s0	@ int
	strh	r3, [r5, #2]!	@ movhi
	strh	r7, [r6, #2]!	@ movhi
	bne	.L2
	vldm	sp!, {d8-d14}
	pop	{r4, r5, r6, r7, r8, pc}
.L7:
	.align	3
.L6:
	.word	0
	.word	1092519040
	.word	1403573393
	.word	1092089836
	.word	-1751685765
	.word	1093452571
	.word	0
	.word	1088421824
	.size	filter_init, .-filter_init
	.section	.rodata.str1.4,"aMS",%progbits,1
	.align	2
.LC0:
	.ascii	"Y[%2d] = %+6hi = %04hX ....... x[%2d] = %8.5f \012\000"
	.section	.text.startup,"ax",%progbits
	.align	2
	.global	main
	.syntax unified
	.arm
	.type	main, %function
main:
	@ args = 0, pretend = 0, frame = 24
	@ frame_needed = 0, uses_anonymous_args = 0
	movw	r1, #:lower16:.LANCHOR0
	movt	r1, #:upper16:.LANCHOR0
	push	{r4, r5, r6, r7, r8, r9, r10, fp, lr}
	add	r0, r1, #256
	vpush.64	{d8, d9, d10, d11, d12, d13, d14, d15}
	ldr	fp, .L12+136
	sub	sp, sp, #44
	ldr	r4, .L12+140
	bl	filter_init
	vldr	d14, .L12
	vldr	d15, .L12+8
	vldr	d26, .L12+16
	vldr	d27, .L12+24
	vldr	d12, .L12+32
	vldr	d13, .L12+40
	vldr	d10, .L12+48
	vldr	d11, .L12+56
	vldr	d8, .L12+64
	vldr	d9, .L12+72
	str	fp, [sp, #20]
	mov	r5, #0
.L9:
	str	r5, [sp]
	add	r3, r4, #54
	sub	r1, r4, #56
	sub	r2, r4, #40
	vld1.16	{q10}, [r3]
	vld1.16	{q12}, [r1]
	vtbl.8	d22, {d20, d21}, d26
	vtbl.8	d23, {d20, d21}, d27
	vmovl.s16 q1, d22
	vmovl.s16 q11, d23
	vaddw.s16	q1, q1, d24
	add	r3, r4, #38
	sub	r1, r4, #24
	vld1.16	{q8}, [r2]
	vld1.16	{q15}, [r3]
	vaddw.s16	q11, q11, d25
	vmull.s32 q0, d2, d14
	vmull.s32 q1, d3, d15
	vtbl.8	d20, {d30, d31}, d26
	vadd.i64	q0, q0, q1
	vmovl.s16 q2, d16
	vmull.s32 q9, d22, d12
	vaddw.s16	q2, q2, d20
	vadd.i64	q9, q9, q0
	vmull.s32 q11, d23, d13
	add	r3, r4, #22
	add	r8, r4, #14
	vtbl.8	d21, {d30, d31}, d27
	vld1.16	{q14}, [r3]
	vadd.i64	q11, q11, q9
	vmull.s32 q15, d4, d10
	vmovl.s16 q8, d17
	vadd.i64	q15, q15, q11
	vtbl.8	d6, {d28, d29}, d26
	vtbl.8	d7, {d28, d29}, d27
	vaddw.s16	q8, q8, d21
	vmull.s32 q2, d5, d11
	vld1.16	{q10}, [r1]
	vadd.i64	q2, q2, q15
	vmovl.s16 q14, d6
	vmull.s32 q0, d16, d8
	vmovl.s16 q3, d7
	vadd.i64	q0, q0, q2
	vaddw.s16	q3, q3, d21
	vaddw.s16	q14, q14, d20
	vldr	d21, .L12+80
	vmull.s32 q8, d17, d9
	add	r3, sp, #24
	sub	r2, r4, #8
	vmull.s32 q1, d28, d21
	vst1.64	{d26-d27}, [r3:64]
	vadd.i64	q8, q8, q0
	vldr	d26, .L12+88
	vldr	d27, .L12+96
	vld1.16	{d21}, [r8]
	vadd.i64	q8, q1, q8
	vmull.s32 q14, d29, d27
	vldr	d18, .L12+104
	vldr	d19, .L12+112
	vld1.16	{d22}, [r2]
	vrev64.16	d21, d21
	vmull.s32 q15, d6, d18
	vadd.i64	q14, q14, q8
	vmovl.s16 q2, d21
	vmovl.s16 q11, d22
	vmull.s32 q3, d7, d19
	vadd.i64	q15, q15, q14
	mov	r3, r4
	movw	r7, #49661
	ldrsh	ip, [r4, #2]!
	movw	r6, #16225
	vadd.i32	d2, d22, d4
	vldr	d24, .L12+120
	ldrsh	r1, [r3]
	vadd.i64	q3, q3, q15
	ldrsh	lr, [r3, #12]
	ldrsh	r3, [r4, #8]
	add	lr, lr, r1
	add	ip, ip, r3
	ldrsh	r1, [r4, #6]
	ldrsh	r3, [r4, #2]
	vmull.s32 q1, d2, d24
	vmov	r10, fp, d7  @ v2di
	add	r1, r1, r3
	ldrsh	r3, [r4, #66]
	vldr	d20, .L12+128
	vadd.i32	d4, d23, d5
	vmov	s3, r3	@ int
	vmov	r3, s12	@ int
	vmov	r8, s4	@ int
	vmov	r2, s13	@ int
	vmov	r9, s5	@ int
	adds	r3, r10, r3
	adc	r2, fp, r2
	adds	r3, r3, r8
	vmull.s32 q2, d4, d20
	adc	r9, r2, r9
	vmov	r2, s6	@ int
	movt	r7, 61978
	adds	r3, r3, r2
	vmov	r2, s7	@ int
	ldrsh	r0, [r4, #4]
	adc	r9, r9, r2
	vmov	r2, s8	@ int
	movt	r6, 755
	adds	r3, r3, r2
	vmov	r2, s9	@ int
	vcvt.f32.s32	s3, s3, #15
	adc	r9, r9, r2
	vmov	r2, s10	@ int
	asr	r8, r0, #31
	adds	r3, r3, r2
	vmov	r2, s11	@ int
	vcvt.f64.f32	d16, s3
	adc	r9, r9, r2
	movw	r2, #46079
	smlal	r3, r9, lr, r7
	movt	r2, 7808
	movw	r7, #10815
	movt	r7, 5658
	mov	lr, r9
	smlal	r3, lr, ip, r6
	umull	ip, r6, r0, r2
	smlal	r3, lr, r1, r7
	mla	r2, r2, r8, r6
	adds	r3, ip, r3
	movw	r0, #:lower16:.LC0
	adc	r2, r2, lr
	adds	r3, r3, #1073741824
	adc	r2, r2, #0
	mov	r1, r5
	lsr	r3, r3, #31
	add	r5, r5, #1
	orr	r3, r3, r2, lsl #1
	ldr	r2, [sp, #20]
	sxth	r3, r3
	vstr.64	d16, [sp, #8]
	movt	r0, #:upper16:.LC0
	strh	r3, [r2, #2]!	@ movhi
	str	r2, [sp, #20]
	mov	r2, r3
	bl	printf
	add	r3, sp, #24
	cmp	r5, #128
	vld1.64	{d26-d27}, [r3:64]
	bne	.L9
	mov	r0, #0
	add	sp, sp, #44
	@ sp needed
	vldm	sp!, {d8-d15}
	pop	{r4, r5, r6, r7, r8, r9, r10, fp, pc}
.L13:
	.align	3
.L12:
	.word	7748
	.word	73399
	.word	349408
	.word	1082463
	.byte	14
	.byte	15
	.byte	12
	.byte	13
	.byte	10
	.byte	11
	.byte	8
	.byte	9
	.byte	6
	.byte	7
	.byte	4
	.byte	5
	.byte	2
	.byte	3
	.byte	0
	.byte	1
	.word	2362716
	.word	3618391
	.word	3340231
	.word	-147851
	.word	-6761773
	.word	-13197424
	.word	-14440586
	.word	-8490922
	.word	-45977
	.word	2581995
	.word	-2951945
	.word	-6647004
	.word	6286445
	.word	36974201
	.word	6286445
	.word	36974201
	.word	63373259
	.word	57041213
	.word	15808406
	.word	-24098848
	.word	-21057872
	.word	18749939
	.word	29093426
	.word	-55447619
	.word	-213049562
	.word	-317463426
	.word	.LANCHOR0-2
	.word	.LANCHOR0+312
	.size	main, .-main
	.global	C
	.global	Y
	.global	X
	.section	.rodata
	.align	3
	.type	C, %object
	.size	C, 252
C:
	.word	7748
	.word	73399
	.word	349408
	.word	1082463
	.word	2362716
	.word	3618391
	.word	3340231
	.word	-147851
	.word	-6761773
	.word	-13197424
	.word	-14440586
	.word	-8490922
	.word	-45977
	.word	2581995
	.word	-2951945
	.word	-6647004
	.word	6286445
	.word	36974201
	.word	63373259
	.word	57041213
	.word	15808406
	.word	-24098848
	.word	-21057872
	.word	18749939
	.word	29093426
	.word	-55447619
	.word	-213049562
	.word	-317463426
	.word	-233127427
	.word	49495905
	.word	370813503
	.word	511751167
	.word	370813503
	.word	49495905
	.word	-233127427
	.word	-317463426
	.word	-213049562
	.word	-55447619
	.word	29093426
	.word	18749939
	.word	-21057872
	.word	-24098848
	.word	15808406
	.word	57041213
	.word	63373259
	.word	36974201
	.word	6286445
	.word	-6647004
	.word	-2951945
	.word	2581995
	.word	-45977
	.word	-8490922
	.word	-14440586
	.word	-13197424
	.word	-6761773
	.word	-147851
	.word	3340231
	.word	3618391
	.word	2362716
	.word	1082463
	.word	349408
	.word	73399
	.word	7748
	.bss
	.align	3
	.set	.LANCHOR0,. + 0
	.type	Y, %object
	.size	Y, 256
Y:
	.space	256
	.type	X, %object
	.size	X, 380
X:
	.space	380
	.ident	"GCC: (Arm GNU Toolchain 14.2.Rel1 (Build arm-14.52)) 14.2.1 20241119"
	.section	.note.GNU-stack,"",%progbits
