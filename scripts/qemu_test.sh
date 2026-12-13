#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
#
# Host-side virtual test for the freestanding loader.
#
# The kernel modules need the real earth tree to build, but the loader's ELF
# symbol rewriting, kallsyms parsing and module_layout CRC patching are pure
# userspace logic.  This script cross-builds loader/qxd from source and runs
# them under qemu-aarch64 (user mode) against the committed .ko files and
# symbol maps, so a broken patch path fails without a device.
#
# Usage: ./scripts/qemu_test.sh
# Requires: aarch64-linux-gnu-gcc, qemu-aarch64
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
OUT="${OUT:-$ROOT/build/qemu}"
CC="${CC:-aarch64-linux-gnu-gcc}"
QEMU="${QEMU:-qemu-aarch64}"
CFLAGS="${CFLAGS:--static -nostdlib -ffreestanding -fno-stack-protector -fno-pie -no-pie -Os -Wall -Wextra -Wno-attributes}"

# Missing tools are a failure, not a pass: CI installs both, and a local
# "skip" that exits 0 looks exactly like a green test. Set QEMU_TEST_SKIP=1
# to explicitly allow skipping on a machine without the toolchain.
if ! command -v "$CC" >/dev/null 2>&1; then
	echo "missing: $CC not found (install gcc-aarch64-linux-gnu)" >&2
	[ "${QEMU_TEST_SKIP:-0}" = 1 ] && exit 0
	exit 1
fi
if ! command -v "$QEMU" >/dev/null 2>&1; then
	echo "missing: $QEMU not found (install qemu-user)" >&2
	[ "${QEMU_TEST_SKIP:-0}" = 1 ] && exit 0
	exit 1
fi

mkdir -p "$OUT"
echo "== cross-build loader + qxd =="
$CC $CFLAGS -o "$OUT/loader" "$ROOT/loader/loader.c"
$CC $CFLAGS -o "$OUT/qxd" "$ROOT/loader/qxd.c"

fail=0
check_patch() {
	local map="$1" ko="$2" out
	out=$("$QEMU" "$OUT/loader" --symmap "$ROOT/dist/$map.map" -n "$ROOT/dist/$ko.ko" 2>&1)
	echo "$out" | sed "s/^/  /"
	if ! echo "$out" | grep -q 'missing=0'; then
		echo "FAIL: $ko.ko did not resolve against $map.map" >&2
		fail=1
	fi
}

for map in symbols-apatch symbols-droidspaces; do
	for ko in nb9 qx; do
		echo "== $ko.ko <- $map.map =="
		check_patch "$map" "$ko"
	done
done

echo "== module_layout CRC directive =="
out=$("$QEMU" "$OUT/loader" -v --fallback "$ROOT/dist/symbols-apatch.map" \
	-n "$ROOT/dist/nb9.ko" 2>&1)
echo "$out" | grep -q 'module_layout crc' || {
	echo "FAIL: module_layout CRC was not applied" >&2
	fail=1
}

if [ "$fail" -ne 0 ]; then
	echo "qemu test FAILED" >&2
	exit 1
fi
echo "all qemu checks passed"
