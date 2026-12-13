/*
 * SPDX-License-Identifier: MIT
 * License: MIT
 *
 * nb9-hook
 * Author: mahdi bin iqbal <islamdmahadi943@gmail.com>
 * Copyright (c) 2026 mahdi bin iqbal <islamdmahadi943@gmail.com>
 */

#include <linux/linkage.h>

#define NB9_CMD_LO 601
#define NB9_CMD_HI 632

	.text
ENTRY(nb9_entry)
	ldr	x1, [x0, #8]
	sub	x1, x1, #NB9_CMD_LO
	cmp	x1, #(NB9_CMD_HI - NB9_CMD_LO)
	b.hi	1f

	b	nb9_dispatch_regs

1:

	adrp	x16, nb9_orig_ioctl
	ldr	x16, [x16, #:lo12:nb9_orig_ioctl]
	br	x16
ENDPROC(nb9_entry)
