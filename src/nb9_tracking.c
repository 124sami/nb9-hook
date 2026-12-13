/*
 * SPDX-License-Identifier: MIT
 * License: MIT
 *
 * nb9-hook
 * Author: mahdi bin iqbal <islamdmahadi943@gmail.com>
 * Copyright (c) 2026 mahdi bin iqbal <islamdmahadi943@gmail.com>
 */

#include <linux/module.h>
#include <linux/kernel.h>
#include <linux/uaccess.h>
#include <linux/ptrace.h>
#include <linux/spinlock.h>

#include "nb9.h"

struct nb9_tracking_state nb9_tracking;
static DEFINE_SPINLOCK(nb9_tracking_lock);

long nb9_tracking_set(u64 uarg)
{
	TRACKING_DATA d;
	unsigned long flags;

	if (!uarg)
		return -EINVAL;
	if (copy_from_user(&d, (void __user *)uarg, sizeof(d)))
		return -EFAULT;

	spin_lock_irqsave(&nb9_tracking_lock, flags);
	nb9_tracking.active = d.is_active ? true : false;
	nb9_tracking.bp_addr = d.bp_addr;
	memcpy(&nb9_tracking.x, &d.x, sizeof(nb9_tracking.x));
	memcpy(&nb9_tracking.y, &d.y, sizeof(nb9_tracking.y));
	memcpy(&nb9_tracking.z, &d.z, sizeof(nb9_tracking.z));
	spin_unlock_irqrestore(&nb9_tracking_lock, flags);
	return 0;
}

void nb9_tracking_apply(struct pt_regs *regs, u64 addr)
{
	unsigned long flags;

	if (!regs)
		return;

	spin_lock_irqsave(&nb9_tracking_lock, flags);
	if (nb9_tracking.active &&
	    (!nb9_tracking.bp_addr || nb9_tracking.bp_addr == addr)) {
		regs->regs[0] = (regs->regs[0] & ~0xffffffffULL) | nb9_tracking.x;
		regs->regs[1] = (regs->regs[1] & ~0xffffffffULL) | nb9_tracking.y;
		regs->regs[2] = (regs->regs[2] & ~0xffffffffULL) | nb9_tracking.z;
	}
	spin_unlock_irqrestore(&nb9_tracking_lock, flags);
}
