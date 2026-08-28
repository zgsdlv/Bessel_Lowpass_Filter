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
	@ args = 0, pretend = 0, frame = 0
	@ frame_needed = 0, uses_anonymous_args = 0
	push	{r4, r5, r6, r7, r8, r9, r10, fp, lr}
	movw	r1, #:lower16:.LANCHOR0
	vpush.64	{d8}
	vldr.32	s16, .L14
	movw	r6, #46079
	movt	r1, #:upper16:.LANCHOR0
	movw	r8, #:lower16:.LC0
	ldr	r5, .L14+4
	sub	sp, sp, #20
	ldr	r7, .L14+8
	add	r0, r1, #256
	movt	r6, 7808
	mov	r9, #0
	movt	r8, #:upper16:.LC0
	bl	filter_init
	ldr	r4, .L14+12
.L9:
	movw	r1, #:lower16:.LANCHOR1
	mov	r2, #0
	movt	r1, #:upper16:.LANCHOR1
	add	r10, r5, #66
	sub	lr, r5, #62
	mov	ip, r2
.L10:
	ldr	r0, [r1], #4
	ldrsh	r3, [r10, #-2]!
	ldrsh	fp, [lr, #2]!
	cmp	r4, r1
	add	r3, r3, fp
	smlal	r2, ip, r0, r3
	bne	.L10
	ldrsh	r10, [r5, #2]!
	mov	r1, r9
	str	r9, [sp]
	mov	r0, r8
	ldrsh	r3, [r5, #62]
	add	r9, r9, #1
	vmov	s15, r3	@ int
	umull	r3, lr, r10, r6
	asr	r10, r10, #31
	adds	r3, r3, r2
	vcvt.f32.s32	s15, s15
	mla	r2, r6, r10, lr
	adc	r2, r2, ip
	adds	r3, r3, #1073741824
	vmul.f32	s15, s15, s16
	adc	r2, r2, #0
	lsr	r3, r3, #31
	orr	r3, r3, r2, lsl #1
	vcvt.f64.f32	d16, s15
	sxth	r3, r3
	mov	r2, r3
	vstr.64	d16, [sp, #8]
	strh	r3, [r7, #2]!	@ movhi
	bl	printf
	cmp	r9, #128
	bne	.L9
	mov	r0, #0
	add	sp, sp, #20
	@ sp needed
	vldm	sp!, {d8}
	pop	{r4, r5, r6, r7, r8, r9, r10, fp, pc}
.L15:
	.align	2
.L14:
	.word	939524096
	.word	.LANCHOR0+316
	.word	.LANCHOR0-2
	.word	.LANCHOR1+124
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
