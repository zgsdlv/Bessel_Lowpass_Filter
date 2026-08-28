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
	.file	"FIR_opt4_neon.c"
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
	@ args = 0, pretend = 0, frame = 8
	@ frame_needed = 0, uses_anonymous_args = 0
	movw	r1, #:lower16:.LANCHOR0
	movt	r1, #:upper16:.LANCHOR0
	push	{r4, r5, r6, r7, r8, r9, r10, fp, lr}
	add	r0, r1, #256
	vpush.64	{d8}
	vpush.64	{d10, d11}
	vldr.32	s16, .L12
	sub	sp, sp, #28
	ldr	r4, .L12+4
	bl	filter_init
	ldr	r6, .L12+8
	movw	r3, #:lower16:.LANCHOR1
	movt	r3, #:upper16:.LANCHOR1
	movw	r7, #49661
	movt	r7, 61978
	movw	fp, #16225
	movt	fp, 755
	movw	r10, #10815
	movt	r10, 5658
	movw	r5, #46079
	movt	r5, 7808
	mov	r9, #0
	vld1.32	{d10-d11}, [r3:64]
	add	r8, r3, #16
	add	r3, r3, #96
	str	r3, [sp, #20]
.L9:
	ldr	r3, .L12+12
	str	r9, [sp]
	vld1.32	{d30-d31}, [r3:64]
	ldrsh	r0, [r4, #12]
	add	r3, r3, #16
	vmov.i32	q8, #0  @ v2di
	vld1.32	{d26-d27}, [r3:64]
	add	r3, r3, #16
	vmov	q3, q8  @ v2di
	vld1.32	{d24-d25}, [r3:64]
	add	r3, r3, #16
	vld1.32	{d4-d5}, [r8:64]
	vld1.32	{d22-d23}, [r3:64]
	ldr	r3, [sp, #20]
	vld1.32	{d18-d19}, [r3:64]
	add	r3, r4, #62
	vld1.16	{d21}, [r3]
	sub	r3, r4, #56
	vrev64.16	d21, d21
	vld1.16	{d28}, [r3]
	add	r3, r4, #54
	vaddl.s16	q14, d21, d28
	vld1.16	{d21}, [r3]
	sub	r3, r4, #48
	vmlal.s32	q3, d10, d28
	vrev64.16	d21, d21
	vld1.16	{d28}, [r3]
	add	r3, r4, #46
	vmlal.s32	q8, d11, d29
	vaddl.s16	q14, d21, d28
	vld1.16	{d21}, [r3]
	sub	r3, r4, #40
	vmlal.s32	q3, d4, d28
	vrev64.16	d21, d21
	vld1.16	{d28}, [r3]
	add	r3, r4, #38
	vmlal.s32	q8, d5, d29
	vld1.16	{d20}, [r3]
	vaddl.s16	q14, d21, d28
	sub	r3, r4, #32
	vrev64.16	d20, d20
	vld1.16	{d21}, [r3]
	vmlal.s32	q3, d30, d28
	vmlal.s32	q8, d31, d29
	vaddl.s16	q10, d20, d21
	add	r3, r4, #30
	vmlal.s32	q3, d26, d20
	vld1.16	{d20}, [r3]
	sub	r3, r4, #24
	vmlal.s32	q8, d27, d21
	vrev64.16	d20, d20
	vld1.16	{d21}, [r3]
	add	r3, r4, #22
	vaddl.s16	q10, d20, d21
	vmlal.s32	q3, d24, d20
	vld1.16	{d20}, [r3]
	sub	r3, r4, #16
	vmlal.s32	q8, d25, d21
	vrev64.16	d20, d20
	vld1.16	{d21}, [r3]
	add	r3, r4, #14
	vaddl.s16	q10, d20, d21
	vmlal.s32	q3, d22, d20
	vld1.16	{d20}, [r3]
	sub	r3, r4, #8
	add	r4, r4, #2
	vmlal.s32	q8, d23, d21
	vrev64.16	d20, d20
	vld1.16	{d21}, [r3]
	ldrsh	r3, [r4, #-2]
	vaddl.s16	q10, d20, d21
	ldrsh	r2, [r4]
	add	r0, r0, r3
	vmlal.s32	q8, d19, d21
	vmlal.s32	q3, d18, d20
	ldrsh	r3, [r4, #8]
	add	r3, r3, r2
	vadd.i64	q3, q3, q8
	vmov	r1, s12	@ int
	vmov	r2, s14	@ int
	vmov	ip, s13	@ int
	adds	r2, r2, r1
	ldrsh	r1, [r4, #66]
	vmov	s11, r1	@ int
	vmov	r1, s15	@ int
	adc	r1, r1, ip
	vcvt.f32.s32	s11, s11
	smlal	r2, r1, r0, r7
	smlal	r2, r1, r3, fp
	vmul.f32	s11, s11, s16
	vcvt.f64.f32	d16, s11
	vstr.64	d16, [sp, #8]
	ldrsh	ip, [r4, #2]
	ldrsh	r0, [r4, #6]
	ldrsh	r3, [r4, #4]
	add	r0, r0, ip
	smlal	r2, r1, r0, r10
	asr	ip, r3, #31
	umull	r3, r0, r3, r5
	mla	r0, r5, ip, r0
	adds	r3, r3, r2
	adc	r2, r0, r1
	adds	r3, r3, #1073741824
	adc	r2, r2, #0
	movw	r0, #:lower16:.LC0
	lsr	r3, r3, #31
	mov	r1, r9
	orr	r3, r3, r2, lsl #1
	add	r9, r9, #1
	movt	r0, #:upper16:.LC0
	sxth	r3, r3
	strh	r3, [r6, #2]!	@ movhi
	mov	r2, r3
	bl	printf
	cmp	r9, #128
	bne	.L9
	mov	r0, #0
	add	sp, sp, #28
	@ sp needed
	vldm	sp!, {d10-d11}
	vldm	sp!, {d8}
	pop	{r4, r5, r6, r7, r8, r9, r10, fp, pc}
.L13:
	.align	2
.L12:
	.word	939524096
	.word	.LANCHOR0+312
	.word	.LANCHOR0-2
	.word	.LANCHOR1+32
	.size	main, .-main
	.global	C
	.global	Y
	.global	X
	.section	.rodata
	.align	3
	.set	.LANCHOR1,. + 0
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
