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
	mov	r7, #0
	vpush.64	{d8}
	movt	r1, #:upper16:.LANCHOR0
	sub	sp, sp, #36
	vldr.32	s16, .L18
	add	r0, r1, #256
	ldr	r10, .L18+4
	bl	filter_init
	ldr	r6, .L18+8
	movw	r0, #46079
	ldr	r3, .L18+12
	movt	r0, 7808
	str	r7, [sp, #16]
	str	r3, [sp, #20]
	str	r0, [sp, #28]
.L9:
	ldr	r3, [sp, #16]
	mov	ip, #0
	ldr	r5, .L18+16
	sub	r8, r10, #124
	str	r7, [sp, #24]
	sub	r4, r7, #62
	mov	r1, r10
	mov	r9, ip
	sub	fp, r3, #62
.L12:
	sub	r2, fp, r4
	mov	r3, #0
	cmp	r2, r3
	mov	r2, r3
	sub	r1, r1, #2
	ldrshge	r3, [r1, #2]
	asrge	r2, r3, #31
	cmp	r4, #0
	add	r4, r4, #1
	blt	.L11
	ldrsh	r0, [r8]
	adds	r3, r0, r3
	adc	r2, r2, r0, asr #31
.L11:
	ldr	r0, [r5, #4]!
	add	r8, r8, #2
	asr	r7, r0, #31
	mul	r2, r0, r2
	mla	r2, r3, r7, r2
	umull	lr, r0, r0, r3
	adds	lr, lr, ip
	add	r2, r2, r0
	mov	ip, lr
	adc	r9, r2, r9
	cmp	r5, r6
	bne	.L12
	ldr	r7, [sp, #24]
	cmp	r7, #30
	ble	.L13
	ldrsh	r2, [r10, #-62]
	ldr	r0, [sp, #28]
	umull	r3, r1, r2, r0
	asr	r2, r2, #31
	mla	r2, r0, r2, r1
	adds	r3, r3, lr
	adc	r9, r2, r9
	mov	ip, r3
.L13:
	ldrsh	r3, [r10], #2
	movw	r0, #:lower16:.LC0
	str	r7, [sp]
	mov	r1, r7
	vmov	s15, r3	@ int
	movt	r0, #:upper16:.LC0
	adds	r3, ip, #1073741824
	adc	r9, r9, #0
	add	r7, r7, #1
	lsr	r3, r3, #31
	vcvt.f32.s32	s15, s15
	ldr	ip, [sp, #20]
	orr	r3, r3, r9, lsl #1
	sxth	r3, r3
	vmul.f32	s15, s15, s16
	mov	r2, r3
	strh	r3, [ip, #2]!	@ movhi
	str	ip, [sp, #20]
	vcvt.f64.f32	d16, s15
	vstr.64	d16, [sp, #8]
	bl	printf
	ldr	r3, [sp, #16]
	cmp	r7, #128
	add	r3, r3, #2
	str	r3, [sp, #16]
	bne	.L9
	mov	r0, #0
	add	sp, sp, #36
	@ sp needed
	vldm	sp!, {d8}
	pop	{r4, r5, r6, r7, r8, r9, r10, fp, pc}
.L19:
	.align	2
.L18:
	.word	939524096
	.word	.LANCHOR0+256
	.word	.LANCHOR1+120
	.word	.LANCHOR0-2
	.word	.LANCHOR1-4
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
