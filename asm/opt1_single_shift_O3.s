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
	.file	"FIR_opt1_single_shift.c"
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
	@ args = 0, pretend = 0, frame = 0
	@ frame_needed = 0, uses_anonymous_args = 0
	movw	r1, #:lower16:.LANCHOR0
	push	{r4, r5, r6, r7, r8, r9, lr}
	mov	r6, #0
	movt	r1, #:upper16:.LANCHOR0
	ldr	r5, .L36+256
	add	r0, r1, #256
	vpush.64	{d8, d9, d10, d11, d12, d13, d14, d15}
	sub	sp, sp, #20
	add	r4, r5, #256
	vldr	d12, .L36
	vldr	d13, .L36+8
	vldr	d10, .L36+16
	vldr	d11, .L36+24
	vldr	d8, .L36+32
	vldr	d9, .L36+40
	vldr	d14, .L36+48
	vldr	d15, .L36+56
	bl	filter_init
	b	.L9
.L35:
	sub	r2, r4, #12
	sub	r0, r4, #28
	lsr	r3, r1, #3
	vld1.16	{q9}, [r2]
	cmp	r3, #1
	vtbl.8	d16, {d18, d19}, d12
	vtbl.8	d17, {d18, d19}, d13
	vmovl.s16 q9, d16
	vmovl.s16 q8, d17
	vmull.s32 q12, d18, d10
	vmull.s32 q9, d19, d11
	vmull.s32 q10, d16, d8
	vadd.i64	q9, q12, q9
	vmull.s32 q8, d17, d9
	vadd.i64	q9, q10, q9
	vadd.i64	q8, q8, q9
	beq	.L11
	vld1.16	{q10}, [r0]
	vldr	d22, .L36+64
	vtbl.8	d18, {d20, d21}, d12
	vtbl.8	d19, {d20, d21}, d13
	vmovl.s16 q10, d18
	vmovl.s16 q9, d19
	vmull.s32 q13, d20, d14
	vmull.s32 q10, d21, d15
	vadd.i64	q8, q13, q8
	vmull.s32 q12, d18, d22
	vadd.i64	q8, q10, q8
	vldr	d22, .L36+72
	vldr	d23, .L36+80
	vadd.i64	q8, q12, q8
	vmull.s32 q9, d19, d23
	cmp	r3, #2
	sub	r2, r4, #44
	vadd.i64	q8, q9, q8
	beq	.L11
	vld1.16	{q10}, [r2]
	vldr	d22, .L36+88
	vtbl.8	d18, {d20, d21}, d12
	vtbl.8	d19, {d20, d21}, d13
	vmovl.s16 q10, d18
	vldr	d28, .L36+96
	vldr	d29, .L36+104
	vmull.s32 q13, d20, d22
	vldr	d22, .L36+112
	vldr	d23, .L36+120
	vmovl.s16 q9, d19
	vmull.s32 q10, d21, d23
	vadd.i64	q8, q13, q8
	vmull.s32 q12, d18, d28
	vadd.i64	q8, q10, q8
	vmull.s32 q9, d19, d29
	vadd.i64	q8, q12, q8
	cmp	r3, #3
	sub	r2, r4, #60
	vadd.i64	q8, q9, q8
	beq	.L11
	vld1.16	{q10}, [r2]
	vldr	d24, .L36+128
	vldr	d25, .L36+136
	vtbl.8	d18, {d20, d21}, d12
	vtbl.8	d19, {d20, d21}, d13
	vmovl.s16 q10, d18
	vldr	d28, .L36+144
	vldr	d29, .L36+152
	vmull.s32 q13, d20, d24
	vmovl.s16 q9, d19
	vmull.s32 q10, d21, d25
	vadd.i64	q8, q13, q8
	vmull.s32 q12, d18, d28
	vadd.i64	q8, q10, q8
	vmull.s32 q9, d19, d29
	vadd.i64	q8, q12, q8
	cmp	r3, #4
	sub	r2, r4, #76
	vadd.i64	q8, q9, q8
	beq	.L11
	vld1.16	{q10}, [r2]
	vldr	d24, .L36+160
	vldr	d25, .L36+168
	vtbl.8	d18, {d20, d21}, d12
	vtbl.8	d19, {d20, d21}, d13
	vmovl.s16 q10, d18
	vldr	d28, .L36+176
	vldr	d29, .L36+184
	vmull.s32 q13, d20, d24
	vmovl.s16 q9, d19
	vmull.s32 q10, d21, d25
	vadd.i64	q8, q13, q8
	vmull.s32 q12, d18, d28
	vadd.i64	q8, q10, q8
	vmull.s32 q9, d19, d29
	vadd.i64	q8, q12, q8
	cmp	r3, #5
	sub	r2, r4, #92
	vadd.i64	q8, q9, q8
	beq	.L11
	vld1.16	{q10}, [r2]
	vldr	d24, .L36+192
	vldr	d25, .L36+200
	vtbl.8	d18, {d20, d21}, d12
	vtbl.8	d19, {d20, d21}, d13
	vmovl.s16 q10, d18
	vldr	d28, .L36+208
	vldr	d29, .L36+216
	vmull.s32 q13, d20, d24
	vmovl.s16 q9, d19
	vmull.s32 q10, d21, d25
	vadd.i64	q8, q13, q8
	vmull.s32 q12, d18, d28
	vadd.i64	q8, q10, q8
	vmull.s32 q9, d19, d29
	vadd.i64	q8, q12, q8
	cmp	r3, #7
	sub	r3, r4, #108
	vadd.i64	q8, q9, q8
	bne	.L11
	vld1.16	{q10}, [r3]
	vldr	d24, .L36+224
	vldr	d25, .L36+232
	vtbl.8	d18, {d20, d21}, d12
	vtbl.8	d19, {d20, d21}, d13
	vmovl.s16 q10, d18
	vldr	d28, .L36+240
	vldr	d29, .L36+248
	vmull.s32 q13, d20, d24
	vmovl.s16 q9, d19
	vmull.s32 q10, d21, d25
	vadd.i64	q8, q13, q8
	vmull.s32 q12, d18, d28
	vadd.i64	q8, q10, q8
	vmull.s32 q9, d19, d29
	vadd.i64	q8, q12, q8
	vadd.i64	q8, q9, q8
.L11:
	vadd.i64	d6, d16, d17
	tst	r1, #7
	bic	r1, r1, #7
	vmov	r3, s12	@ int
	vmov	r2, s13	@ int
	beq	.L10
.L13:
	sub	lr, r6, r1
	movw	r0, #:lower16:.LANCHOR1
	movt	r0, #:upper16:.LANCHOR1
	add	r8, r1, #1
	ldr	r7, .L36+260
	lsl	lr, lr, #1
	ldr	r9, [r0, r1, lsl #2]
	ldrsh	lr, [r7, lr]
	cmp	r8, ip
	smlal	r3, r2, r9, lr
	bgt	.L10
	sub	lr, r6, r8
	add	r9, r1, #2
	ldr	r8, [r0, r8, lsl #2]
	lsl	lr, lr, #1
	cmp	ip, r9
	ldrsh	lr, [r7, lr]
	smlal	r3, r2, r8, lr
	blt	.L10
	sub	lr, r6, r9
	add	r8, r1, #3
	ldr	r9, [r0, r9, lsl #2]
	lsl	lr, lr, #1
	cmp	ip, r8
	ldrsh	lr, [r7, lr]
	smlal	r3, r2, r9, lr
	blt	.L10
	sub	lr, r6, r8
	add	r9, r1, #4
	ldr	r8, [r0, r8, lsl #2]
	lsl	lr, lr, #1
	cmp	ip, r9
	ldrsh	lr, [r7, lr]
	smlal	r3, r2, r8, lr
	blt	.L10
	sub	lr, r6, r9
	add	r8, r1, #5
	ldr	r9, [r0, r9, lsl #2]
	lsl	lr, lr, #1
	cmp	ip, r8
	ldrsh	lr, [r7, lr]
	smlal	r3, r2, r9, lr
	blt	.L10
	sub	lr, r6, r8
	add	r1, r1, #6
	cmp	ip, r1
	lsl	ip, lr, #1
	ldr	r8, [r0, r8, lsl #2]
	ldrsh	ip, [r7, ip]
	smlal	r3, r2, r8, ip
	blt	.L10
	sub	ip, r6, r1
	ldr	r0, [r0, r1, lsl #2]
	lsl	r1, ip, #1
	ldrsh	r1, [r7, r1]
	smlal	r3, r2, r0, r1
.L10:
	ldrsh	r1, [r4, #2]!
	adds	r3, r3, #1073741824
	adc	r2, r2, #0
	movw	r0, #:lower16:.LC0
	vmov	s15, r1	@ int
	lsr	r3, r3, #31
	mov	r1, r6
	orr	r3, r3, r2, lsl #1
	str	r6, [sp]
	sxth	r3, r3
	vcvt.f32.s32	s15, s15, #15
	mov	r2, r3
	strh	r3, [r5, #2]!	@ movhi
	add	r6, r6, #1
	movt	r0, #:upper16:.LC0
	vcvt.f64.f32	d16, s15
	vstr.64	d16, [sp, #8]
	bl	printf
	cmp	r6, #128
	beq	.L12
.L9:
	cmp	r6, #62
	movlt	ip, r6
	movge	ip, #62
	cmp	r6, #6
	add	r1, ip, #1
	bgt	.L35
	mov	r1, #0
	mov	r3, r1
	mov	r2, r1
	b	.L13
.L12:
	mov	r0, #0
	add	sp, sp, #20
	@ sp needed
	vldm	sp!, {d8-d15}
	pop	{r4, r5, r6, r7, r8, r9, pc}
.L37:
	.align	3
.L36:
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
	.word	-45977
	.word	2581995
	.word	-2951945
	.word	-6647004
	.word	6286445
	.word	36974201
	.word	15808406
	.word	-24098848
	.word	-21057872
	.word	18749939
	.word	6286445
	.word	36974201
	.word	63373259
	.word	57041213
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
	.word	.LANCHOR0-2
	.word	.LANCHOR0+256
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
