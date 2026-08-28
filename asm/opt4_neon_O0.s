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
	.file	"FIR_opt4_neon.c"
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
	@ args = 0, pretend = 0, frame = 456
	@ frame_needed = 1, uses_anonymous_args = 0
	push	{r4, r5, r6, r7, r8, r9, fp, lr}
	add	fp, sp, #28
	sub	sp, sp, #472
	movw	r1, #:lower16:Y
	movt	r1, #:upper16:Y
	movw	r0, #:lower16:X
	movt	r0, #:upper16:X
	bl	filter_init
	mov	r5, #0
	b	.L9
.L30:
	vmov.i32	d16, #0  @ di
	vstr.64	d16, [fp, #-156]	@ int
	sub	r3, fp, #396
	mov	r1, r3
	ldrd	r2, [fp, #-156]
	strd	r2, [r1, #-8]
	sub	r3, fp, #396
	mov	r1, r3
	ldrd	r2, [fp, #-156]
	strd	r2, [r1]
	vldr	d16, [fp, #-404]
	vldr	d17, [fp, #-396]
	vstr	d16, [fp, #-52]
	vstr	d17, [fp, #-44]
	vmov.i32	d16, #0  @ di
	vstr.64	d16, [fp, #-148]	@ int
	sub	r3, fp, #412
	mov	r1, r3
	ldrd	r2, [fp, #-148]
	strd	r2, [r1, #-8]
	sub	r3, fp, #412
	mov	r1, r3
	ldrd	r2, [fp, #-148]
	strd	r2, [r1]
	vldr	d16, [fp, #-420]
	vldr	d17, [fp, #-412]
	vstr	d16, [fp, #-68]
	vstr	d17, [fp, #-60]
	mov	r4, #0
	b	.L12
.L24:
	add	r3, r5, r4
	lsl	r2, r3, #1
	movw	r3, #:lower16:X
	movt	r3, #:upper16:X
	add	r3, r2, r3
	str	r3, [fp, #-324]
	ldr	r3, [fp, #-324]
	vld1.16	{d16}, [r3]
	vstr	d16, [fp, #-100]
	add	r3, r5, #62
	sub	r3, r3, r4
	sub	r3, r3, #3
	lsl	r2, r3, #1
	movw	r3, #:lower16:X
	movt	r3, #:upper16:X
	add	r3, r2, r3
	str	r3, [fp, #-320]
	ldr	r3, [fp, #-320]
	vld1.16	{d16}, [r3]
	vstr	d16, [fp, #-316]
	vldr	d16, [fp, #-316]
	vrev64.16	d16, d16
	vstr	d16, [fp, #-108]
	vldr	d16, [fp, #-108]
	vstr	d16, [fp, #-300]
	vldr	d16, [fp, #-100]
	vstr	d16, [fp, #-308]
	vldr	d16, [fp, #-300]
	vldr	d17, [fp, #-308]
	vaddl.s16	q8, d16, d17
	vstr	d16, [fp, #-124]
	vstr	d17, [fp, #-116]
	lsl	r2, r4, #2
	movw	r3, #:lower16:C
	movt	r3, #:upper16:C
	add	r3, r2, r3
	str	r3, [fp, #-288]
	ldr	r3, [fp, #-288]
	vld1.32	{d16-d17}, [r3]
	vstr	d16, [fp, #-140]
	vstr	d17, [fp, #-132]
	vldr	d16, [fp, #-140]
	vldr	d17, [fp, #-132]
	vstr	d16, [fp, #-284]
	vstr	d17, [fp, #-276]
	vldr	d16, [fp, #-284]
	vldr	d17, [fp, #-276]
	vmov	d19, d16  @ v2si
	vldr	d16, [fp, #-124]
	vldr	d17, [fp, #-116]
	vstr	d16, [fp, #-268]
	vstr	d17, [fp, #-260]
	vldr	d16, [fp, #-268]
	vldr	d17, [fp, #-260]
	vmov	d18, d16  @ v2si
	vldr	d16, [fp, #-52]
	vldr	d17, [fp, #-44]
	vstr	d16, [fp, #-236]
	vstr	d17, [fp, #-228]
	vstr	d19, [fp, #-244]
	vstr	d18, [fp, #-252]
	vldr	d16, [fp, #-236]
	vldr	d17, [fp, #-228]
	vldr	d18, [fp, #-244]
	vldr	d19, [fp, #-252]
	vmlal.s32	q8, d18, d19
	vstr	d16, [fp, #-52]
	vstr	d17, [fp, #-44]
	vldr	d16, [fp, #-140]
	vldr	d17, [fp, #-132]
	vstr	d16, [fp, #-220]
	vstr	d17, [fp, #-212]
	vldr	d16, [fp, #-220]
	vldr	d17, [fp, #-212]
	vmov	d19, d17  @ v2si
	vldr	d16, [fp, #-124]
	vldr	d17, [fp, #-116]
	vstr	d16, [fp, #-204]
	vstr	d17, [fp, #-196]
	vldr	d16, [fp, #-204]
	vldr	d17, [fp, #-196]
	vmov	d18, d17  @ v2si
	vldr	d16, [fp, #-68]
	vldr	d17, [fp, #-60]
	vstr	d16, [fp, #-172]
	vstr	d17, [fp, #-164]
	vstr	d19, [fp, #-180]
	vstr	d18, [fp, #-188]
	vldr	d16, [fp, #-172]
	vldr	d17, [fp, #-164]
	vldr	d18, [fp, #-180]
	vldr	d19, [fp, #-188]
	vmlal.s32	q8, d18, d19
	vstr	d16, [fp, #-68]
	vstr	d17, [fp, #-60]
	add	r4, r4, #4
.L12:
	cmp	r4, #27
	ble	.L24
	vldr	d16, [fp, #-52]
	vldr	d17, [fp, #-44]
	vstr	d16, [fp, #-372]
	vstr	d17, [fp, #-364]
	vldr	d16, [fp, #-68]
	vldr	d17, [fp, #-60]
	vstr	d16, [fp, #-388]
	vstr	d17, [fp, #-380]
	vldr	d18, [fp, #-372]
	vldr	d19, [fp, #-364]
	vldr	d16, [fp, #-388]
	vldr	d17, [fp, #-380]
	vadd.i64	q8, q9, q8
	vstr	d16, [fp, #-84]
	vstr	d17, [fp, #-76]
	vldr	d16, [fp, #-84]
	vldr	d17, [fp, #-76]
	vstr	d16, [fp, #-356]
	vstr	d17, [fp, #-348]
	vldr	d16, [fp, #-356]
	vldr	d17, [fp, #-348]
	vmov	r0, r1, d16	@ int
	vldr	d16, [fp, #-84]
	vldr	d17, [fp, #-76]
	vstr	d16, [fp, #-340]
	vstr	d17, [fp, #-332]
	vldr	d16, [fp, #-340]
	vldr	d17, [fp, #-332]
	vmov	r2, r3, d17	@ int
	adds	ip, r0, r2
	str	ip, [fp, #-468]
	adc	r3, r1, r3
	str	r3, [fp, #-464]
	sub	r3, fp, #468
	ldrd	r2, [r3]
	strd	r2, [fp, #-36]
	b	.L28
.L29:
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
	str	r3, [fp, #-88]
	movw	r3, #:lower16:C
	movt	r3, #:upper16:C
	ldr	r3, [r3, r4, lsl #2]
	asr	r2, r3, #31
	str	r3, [fp, #-452]
	str	r2, [fp, #-448]
	ldr	r3, [fp, #-88]
	asr	r2, r3, #31
	str	r3, [fp, #-428]
	str	r2, [fp, #-424]
	sub	r3, fp, #452
	ldrd	r0, [r3]
	mov	r3, r1
	ldr	r2, [fp, #-428]
	mul	r2, r2, r3
	ldr	r3, [fp, #-424]
	mov	ip, r0
	mul	r3, ip, r3
	add	r3, r2, r3
	mov	r2, r0
	ldr	r1, [fp, #-428]
	umull	r6, r7, r2, r1
	add	r3, r3, r7
	mov	r7, r3
	ldrd	r2, [fp, #-36]
	adds	r1, r2, r6
	str	r1, [fp, #-476]
	adc	r3, r3, r7
	str	r3, [fp, #-472]
	sub	r3, fp, #476
	ldrd	r2, [r3]
	strd	r2, [fp, #-36]
	add	r4, r4, #1
.L28:
	cmp	r4, #30
	ble	.L29
	movw	r3, #46079
	movt	r3, 7808
	asr	r2, r3, #31
	str	r3, [fp, #-460]
	str	r2, [fp, #-456]
	add	r3, r5, #31
	movw	r2, #:lower16:X
	movt	r2, #:upper16:X
	lsl	r3, r3, #1
	add	r3, r2, r3
	ldrsh	r3, [r3]
	sxth	r3, r3
	asr	r2, r3, #31
	str	r3, [fp, #-436]
	str	r2, [fp, #-432]
	sub	r3, fp, #460
	ldrd	r0, [r3]
	mov	r3, r1
	ldr	r2, [fp, #-436]
	mul	r2, r2, r3
	ldr	r3, [fp, #-432]
	mov	ip, r0
	mul	r3, ip, r3
	add	r3, r2, r3
	mov	r2, r0
	ldr	r1, [fp, #-436]
	umull	r2, r1, r2, r1
	str	r1, [fp, #-440]
	str	r2, [fp, #-444]
	ldr	r2, [fp, #-440]
	add	r3, r3, r2
	str	r3, [fp, #-440]
	ldrd	r2, [fp, #-36]
	sub	r1, fp, #444
	ldrd	r0, [r1]
	mov	ip, r0
	adds	ip, r2, ip
	str	ip, [fp, #-484]
	adc	r3, r3, r1
	str	r3, [fp, #-480]
	sub	r3, fp, #484
	ldrd	r2, [r3]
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
	vldr.32	s13, .L32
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
	ble	.L30
	mov	r3, #0
	mov	r0, r3
	sub	sp, fp, #28
	@ sp needed
	pop	{r4, r5, r6, r7, r8, r9, fp, pc}
.L33:
	.align	2
.L32:
	.word	1191182336
	.size	main, .-main
	.ident	"GCC: (Arm GNU Toolchain 14.2.Rel1 (Build arm-14.52)) 14.2.1 20241119"
	.section	.note.GNU-stack,"",%progbits
