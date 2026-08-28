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
	.file	"FIR_opt2_symmetry.c"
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
	mov	r6, r0
	vpush.64	{d8, d9, d10, d11, d12, d13, d14}
	vldr.64	d11, .L6
	vldr.64	d10, .L6+8
	vldr.64	d9, .L6+16
	vldr.64	d8, .L6+24
	vmov.f64	d14, #2.5e-1
	mov	r5, r1
	mov	r4, #1
	mov	r7, #0
	strh	r7, [r0]	@ movhi
	strh	r7, [r1]	@ movhi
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
	strh	r3, [r6, #2]!	@ movhi
	strh	r7, [r5, #2]!	@ movhi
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
	@ args = 0, pretend = 0, frame = 16
	@ frame_needed = 0, uses_anonymous_args = 0
	movw	r1, #:lower16:.LANCHOR0
	push	{r4, r5, r6, r7, r8, r9, r10, fp, lr}
	mov	fp, #0
	vpush.64	{d8}
	movt	r1, #:upper16:.LANCHOR0
	sub	sp, sp, #36
	ldr	r5, .L27+4
	add	r0, r1, #256
	vldr.32	s16, .L27
	bl	filter_init
	ldr	r4, .L27+8
	ldr	r3, .L27+12
	str	fp, [sp, #16]
	str	fp, [sp, #20]
	mov	fp, r5
	str	r3, [sp, #24]
.L9:
	ldr	r3, [sp, #16]
	mov	r2, #0
	ldr	r5, .L27+16
	sub	r9, fp, #124
	sub	lr, r3, #62
	mov	r7, fp
	ldr	r3, [sp, #20]
	mov	r8, r2
	sub	r10, r3, #62
.L21:
	sub	r1, r10, lr
	mov	r3, #0
	cmp	r1, r3
	mov	r1, r3
	ldrshge	r3, [r7]
	asrge	r1, r3, #31
	cmp	lr, #0
	blt	.L11
	ldr	ip, [r5, #4]!
	add	lr, lr, #1
	ldrsh	r6, [r9], #2
	sub	r7, r7, #2
	asr	r0, ip, #31
	adds	r3, r6, r3
	adc	r1, r1, r6, asr #31
	mul	r0, r3, r0
	mla	r0, ip, r1, r0
	umull	r3, r6, r3, ip
	adds	r3, r3, r2
	add	r0, r0, r6
	mov	r2, r3
	adc	r8, r0, r8
	cmp	r5, r4
	bne	.L21
.L13:
	ldrsh	r3, [fp], #2
	movw	r0, #:lower16:.LC0
	ldr	r5, [sp, #16]
	vmov	s15, r3	@ int
	ldr	ip, [sp, #24]
	adds	r3, r2, #1073741824
	adc	r8, r8, #0
	mov	r1, r5
	lsr	r3, r3, #31
	vcvt.f32.s32	s15, s15
	orr	r3, r3, r8, lsl #1
	str	r5, [sp]
	sxth	r3, r3
	strh	r3, [ip, #2]!	@ movhi
	mov	r2, r3
	vmul.f32	s15, s15, s16
	movt	r0, #:upper16:.LC0
	str	ip, [sp, #24]
	vcvt.f64.f32	d16, s15
	vstr.64	d16, [sp, #8]
	bl	printf
	ldr	r2, [sp, #20]
	add	r3, r5, #1
	str	r3, [sp, #16]
	cmp	r3, #31
	add	r2, r2, #2
	str	r2, [sp, #20]
	bne	.L9
	ldr	r3, .L27+20
	mov	fp, #62
	vldr.32	s16, .L27
	str	r3, [sp, #24]
	add	r3, r3, #196
	str	fp, [sp, #20]
	add	r5, r3, #62
	movw	r3, #46079
	movt	r3, 7808
	str	r3, [sp, #28]
.L20:
	ldr	r3, [sp, #16]
	mov	r2, #0
	ldr	lr, .L27+16
	sub	r9, r5, #124
	sub	ip, r3, #62
	mov	r7, r5
	ldr	r3, [sp, #20]
	mov	r8, r2
	sub	r10, r3, #62
.L19:
	sub	r1, r10, ip
	mov	r3, #0
	cmp	r1, r3
	mov	r1, r3
	ldrshge	r3, [r7]
	asrge	r1, r3, #31
	cmp	ip, #0
	blt	.L16
	ldr	r6, [lr, #4]!
	add	ip, ip, #1
	ldrsh	fp, [r9], #2
	sub	r7, r7, #2
	asr	r0, r6, #31
	adds	r3, fp, r3
	adc	r1, r1, fp, asr #31
	mul	r0, r3, r0
	mla	r0, r6, r1, r0
	umull	r3, fp, r3, r6
	adds	r3, r3, r2
	add	r0, r0, fp
	mov	r2, r3
	adc	r8, r0, r8
	cmp	lr, r4
	bne	.L19
.L18:
	ldr	r6, [sp, #16]
	movw	r0, #:lower16:.LC0
	ldrsh	r3, [r5, #-62]
	add	r5, r5, #2
	str	r6, [sp]
	ldrsh	r1, [r5, #-2]
	ldr	r7, [sp, #28]
	vmov	s15, r1	@ int
	asr	lr, r3, #31
	mov	r1, r6
	umull	r3, ip, r3, r7
	movt	r0, #:upper16:.LC0
	vcvt.f32.s32	s15, s15
	mla	ip, r7, lr, ip
	adds	r3, r3, r2
	adc	r2, ip, r8
	adds	r3, r3, #1073741824
	vmul.f32	s15, s15, s16
	adc	r2, r2, #0
	lsr	r3, r3, #31
	orr	r3, r3, r2, lsl #1
	vcvt.f64.f32	d16, s15
	sxth	r3, r3
	ldr	r2, [sp, #24]
	strh	r3, [r2, #2]!	@ movhi
	vstr.64	d16, [sp, #8]
	str	r2, [sp, #24]
	mov	r2, r3
	bl	printf
	ldr	r2, [sp, #20]
	add	r3, r6, #1
	str	r3, [sp, #16]
	cmp	r3, #128
	add	r2, r2, #2
	str	r2, [sp, #20]
	bne	.L20
	mov	r0, #0
	add	sp, sp, #36
	@ sp needed
	vldm	sp!, {d8}
	pop	{r4, r5, r6, r7, r8, r9, r10, fp, pc}
.L11:
	ldr	r0, [r5, #4]!
	add	lr, lr, #1
	add	r9, r9, #2
	sub	r7, r7, #2
	asr	ip, r0, #31
	mul	r1, r0, r1
	mla	r1, r3, ip, r1
	umull	r0, r6, r0, r3
	adds	r0, r0, r2
	add	r1, r1, r6
	mov	r2, r0
	adc	r8, r1, r8
	cmp	r5, r4
	bne	.L21
	b	.L13
.L16:
	ldr	r0, [lr, #4]!
	add	ip, ip, #1
	add	r9, r9, #2
	sub	r7, r7, #2
	asr	r6, r0, #31
	mul	r1, r0, r1
	mla	r1, r3, r6, r1
	umull	r0, fp, r0, r3
	adds	r0, r0, r2
	add	r1, r1, fp
	mov	r2, r0
	adc	r8, r1, r8
	cmp	lr, r4
	bne	.L19
	b	.L18
.L28:
	.align	2
.L27:
	.word	939524096
	.word	.LANCHOR0+256
	.word	.LANCHOR1+120
	.word	.LANCHOR0-2
	.word	.LANCHOR1-4
	.word	.LANCHOR0+60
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
	.size	X, 256
X:
	.space	256
	.ident	"GCC: (Arm GNU Toolchain 14.2.Rel1 (Build arm-14.52)) 14.2.1 20241119"
	.section	.note.GNU-stack,"",%progbits
