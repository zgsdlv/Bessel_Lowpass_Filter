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
	.eabi_attribute 30, 6
	.eabi_attribute 34, 1
	.eabi_attribute 18, 4
	.file	"FIR_opt3_padded.c"
	.text
	.global	X
	.bss
	.align	2
	.type	X, %object
	.size	X, 380
X:
	.space	380
	.global	Y
	.align	2
	.type	Y, %object
	.size	Y, 256
Y:
	.space	256
	.global	C
	.section	.rodata
	.align	2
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
	.text
	.align	2
	.global	filter_init
	.syntax unified
	.arm
	.type	filter_init, %function
filter_init:
	@ args = 0, pretend = 0, frame = 24
	@ frame_needed = 1, uses_anonymous_args = 0
	push	{r4, fp, lr}
	vpush.64	{d8}
	add	fp, sp, #16
	sub	sp, sp, #28
	str	r0, [fp, #-40]
	str	r1, [fp, #-44]
	mov	r4, #0
	b	.L2
.L3:
	mov	r3, r4
	lsl	r3, r3, #1
	ldr	r2, [fp, #-40]
	add	r3, r2, r3
	mov	r2, #0
	strh	r2, [r3]	@ movhi
	add	r4, r4, #1
.L2:
	cmp	r4, #61
	ble	.L3
	mov	r4, #0
	b	.L4
.L5:
	vmov	s15, r4	@ int
	vcvt.f64.s32	d17, s15
	vldr.64	d18, .L6
	vdiv.f64	d16, d17, d18
	vstr.64	d16, [fp, #-28]
	vldr.64	d16, [fp, #-28]
	vldr.64	d17, .L6+8
	vmul.f64	d16, d16, d17
	vmov.f64	d0, d16
	bl	sin
	vmov.f64	d16, d0
	vmov.f64	d17, #2.5e-1
	vmul.f64	d8, d16, d17
	vldr.64	d16, [fp, #-28]
	vldr.64	d17, .L6+16
	vmul.f64	d16, d16, d17
	vmov.f64	d0, d16
	bl	sin
	vmov.f64	d16, d0
	vmov.f64	d17, #2.5e-1
	vmul.f64	d16, d16, d17
	vadd.f64	d16, d8, d16
	vstr.64	d16, [fp, #-36]
	vldr.64	d16, [fp, #-36]
	vldr.64	d17, .L6+24
	vmul.f64	d16, d16, d17
	add	r3, r4, #62
	lsl	r3, r3, #1
	ldr	r2, [fp, #-40]
	add	r3, r2, r3
	vcvt.s32.f64	s15, d16
	vmov	r2, s15	@ int
	sxth	r2, r2
	strh	r2, [r3]	@ movhi
	mov	r3, r4
	lsl	r3, r3, #1
	ldr	r2, [fp, #-44]
	add	r3, r2, r3
	mov	r2, #0
	strh	r2, [r3]	@ movhi
	add	r4, r4, #1
.L4:
	cmp	r4, #127
	ble	.L5
	nop
	nop
	sub	sp, fp, #16
	@ sp needed
	vldm	sp!, {d8}
	pop	{r4, fp, pc}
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
	.section	.rodata
	.align	2
.LC0:
	.ascii	"Y[%2d] = %+6hi = %04hX ....... x[%2d] = %8.5f \012\000"
	.text
	.align	2
	.global	main
	.syntax unified
	.arm
	.type	main, %function
main:
	@ args = 0, pretend = 0, frame = 72
	@ frame_needed = 1, uses_anonymous_args = 0
	push	{r4, r5, r6, r7, r8, r9, fp, lr}
	add	fp, sp, #28
	sub	sp, sp, #88
	movw	r1, #:lower16:Y
	movt	r1, #:upper16:Y
	movw	r0, #:lower16:X
	movt	r0, #:upper16:X
	bl	filter_init
	mov	r5, #0
	b	.L9
.L12:
	vmov.i32	d16, #0  @ di
	vstr.64	d16, [fp, #-36]	@ int
	mov	r4, #0
	b	.L10
.L11:
	add	r3, r5, #62
	sub	r3, r3, r4
	movw	r2, #:lower16:X
	movt	r2, #:upper16:X
	lsl	r3, r3, #1
	add	r3, r2, r3
	ldrsh	r3, [r3]
	mov	r1, r3
	add	r3, r5, r4
	movw	r2, #:lower16:X
	movt	r2, #:upper16:X
	lsl	r3, r3, #1
	add	r3, r2, r3
	ldrsh	r3, [r3]
	add	r3, r1, r3
	str	r3, [fp, #-40]
	movw	r3, #:lower16:C
	movt	r3, #:upper16:C
	ldr	r3, [r3, r4, lsl #2]
	asr	r2, r3, #31
	str	r3, [fp, #-76]
	str	r2, [fp, #-72]
	ldr	r3, [fp, #-40]
	asr	r2, r3, #31
	str	r3, [fp, #-52]
	str	r2, [fp, #-48]
	ldrd	r0, [fp, #-76]
	mov	r3, r1
	ldr	r2, [fp, #-52]
	mul	r2, r2, r3
	ldr	r3, [fp, #-48]
	mov	ip, r0
	mul	r3, ip, r3
	add	r3, r2, r3
	mov	r2, r0
	ldr	r1, [fp, #-52]
	umull	r6, r7, r2, r1
	add	r3, r3, r7
	mov	r7, r3
	ldrd	r2, [fp, #-36]
	adds	r1, r2, r6
	str	r1, [fp, #-92]
	adc	r3, r3, r7
	str	r3, [fp, #-88]
	ldrd	r2, [fp, #-92]
	strd	r2, [fp, #-36]
	add	r4, r4, #1
.L10:
	cmp	r4, #30
	ble	.L11
	movw	r3, #46079
	movt	r3, 7808
	asr	r2, r3, #31
	str	r3, [fp, #-84]
	str	r2, [fp, #-80]
	add	r3, r5, #31
	movw	r2, #:lower16:X
	movt	r2, #:upper16:X
	lsl	r3, r3, #1
	add	r3, r2, r3
	ldrsh	r3, [r3]
	sxth	r3, r3
	asr	r2, r3, #31
	str	r3, [fp, #-60]
	str	r2, [fp, #-56]
	ldrd	r0, [fp, #-84]
	mov	r3, r1
	ldr	r2, [fp, #-60]
	mul	r2, r2, r3
	ldr	r3, [fp, #-56]
	mov	ip, r0
	mul	r3, ip, r3
	add	r3, r2, r3
	mov	r2, r0
	ldr	r1, [fp, #-60]
	umull	r2, r1, r2, r1
	str	r1, [fp, #-64]
	str	r2, [fp, #-68]
	ldr	r2, [fp, #-64]
	add	r3, r3, r2
	str	r3, [fp, #-64]
	ldrd	r2, [fp, #-36]
	ldrd	r0, [fp, #-68]
	mov	ip, r0
	adds	ip, r2, ip
	str	ip, [fp, #-100]
	adc	r3, r3, r1
	str	r3, [fp, #-96]
	ldrd	r2, [fp, #-100]
	strd	r2, [fp, #-36]
	ldrd	r2, [fp, #-36]
	adds	r8, r2, #1073741824
	adc	r9, r3, #0
	mov	r2, #0
	mov	r3, #0
	lsr	r2, r8, #31
	orr	r2, r2, r9, lsl #1
	asr	r3, r9, #31
	sxth	r1, r2
	movw	r2, #:lower16:Y
	movt	r2, #:upper16:Y
	lsl	r3, r5, #1
	add	r3, r2, r3
	strh	r1, [r3]	@ movhi
	movw	r2, #:lower16:Y
	movt	r2, #:upper16:Y
	lsl	r3, r5, #1
	add	r3, r2, r3
	ldrsh	r3, [r3]
	mov	r0, r3
	movw	r2, #:lower16:Y
	movt	r2, #:upper16:Y
	lsl	r3, r5, #1
	add	r3, r2, r3
	ldrsh	r3, [r3]
	mov	r1, r3
	add	r3, r5, #62
	movw	r2, #:lower16:X
	movt	r2, #:upper16:X
	lsl	r3, r3, #1
	add	r3, r2, r3
	ldrsh	r3, [r3]
	vmov	s15, r3	@ int
	vcvt.f32.s32	s14, s15
	vldr.32	s13, .L14
	vdiv.f32	s15, s14, s13
	vcvt.f64.f32	d16, s15
	vstr.64	d16, [sp, #8]
	str	r5, [sp]
	mov	r3, r1
	mov	r2, r0
	mov	r1, r5
	movw	r0, #:lower16:.LC0
	movt	r0, #:upper16:.LC0
	bl	printf
	add	r5, r5, #1
.L9:
	cmp	r5, #127
	ble	.L12
	mov	r3, #0
	mov	r0, r3
	sub	sp, fp, #28
	@ sp needed
	pop	{r4, r5, r6, r7, r8, r9, fp, pc}
.L15:
	.align	2
.L14:
	.word	1191182336
	.size	main, .-main
	.ident	"GCC: (Arm GNU Toolchain 14.2.Rel1 (Build arm-14.52)) 14.2.1 20241119"
	.section	.note.GNU-stack,"",%progbits
