#!/system/bin/sh
# SPDX-License-Identifier: MIT
# Self-extracting installer for the QX driver (char device, ioctl 0x800..0x812).
# Run as root:  sh install-qx.sh
set -e

MOD=qx
KIND="QX 0x800..0x812 (char device)"
DIR=/data/local/tmp/qx
PAYLOAD_OFFSET=               12937
LOADER_LEN=                6880
KO_LEN=               52920
QXD_LEN=                1096

say() { echo "[qx] $*"; }
die() { echo "[qx] $*" >&2; exit 1; }

[ "$(id -u)" = "0" ] || die "run as root (su -c 'sh $0')"
mkdir -p "$DIR"

say "extracting loader, qx.ko and qxd"
dd if="$0" of="$DIR/loader" bs=1 skip=$((PAYLOAD_OFFSET)) count=$((LOADER_LEN)) 2>/dev/null
dd if="$0" of="$DIR/$MOD.ko" bs=1 skip=$((PAYLOAD_OFFSET + LOADER_LEN)) count=$((KO_LEN)) 2>/dev/null
dd if="$0" of="$DIR/qxd" bs=1 skip=$((PAYLOAD_OFFSET + LOADER_LEN + KO_LEN)) count=$((QXD_LEN)) 2>/dev/null
chmod 755 "$DIR/loader" "$DIR/qxd"

cat > "$DIR/symbols-apatch.map" <<'SYMBOLMAP_APATCH_EOF'
# earth 4.19.325-cip136-st20 APATCH build
# loader fallback only; guarded by build-id
! module_layout_crc bb5409e7
ffffff80111d2300 T __arch_copy_from_user
ffffff80111d2940 T __arch_copy_to_user
ffffff80102b4730 T __check_object_size
ffffff801029bda0 T __kmalloc
ffffff80105adb50 T __list_add_valid
ffffff80105adc00 T __list_del_entry_valid
ffffff80100b6870 T __put_task_struct
ffffff80102c0ea0 T __register_chrdev
ffffff80100b9f10 T __stack_chk_fail
ffffff801196bcc8 T __stack_chk_guard
ffffff80100e2cd0 T __task_pid_nr_ns
ffffff80102c0e54 T __unregister_chrdev
ffffff801124d690 T _raw_spin_lock_irq
ffffff801124d600 T _raw_spin_lock_irqsave
ffffff801124d904 T _raw_spin_unlock_irq
ffffff801124d8c0 T _raw_spin_unlock_irqrestore
ffffff801124df84 T _raw_write_lock_irqsave
ffffff801124dc50 T _raw_write_unlock_irqrestore
ffffff801027b360 T access_process_vm
ffffff8011d23a60 T arm64_const_caps_ready
ffffff80106ee154 T class_for_each_device
ffffff8011d23670 T cpu_hwcap_keys
ffffff8011d28eb8 T dmesg_restrict
ffffff801012f3a0 T do_syslog
ffffff8011249460 T down_read
ffffff80100e2c54 T find_get_pid
ffffff80100e2a60 T find_pid_ns
ffffff80106e5930 T get_device
ffffff80100e2b30 T get_pid_task
ffffff80100b53b4 T get_task_mm
ffffff8011b190e8 T init_mm
ffffff8011af8f40 T init_pid_ns
ffffff8011aec080 T init_task
ffffff8011bf5a38 T input_class
ffffff8010c68070 T input_event
ffffff8011ad6980 T jiffies
ffffff8010174280 T kallsyms_lookup_name
ffffff8010174420 T kallsyms_lookup_size_offset
ffffff801029a124 T kfree
ffffff801196bf38 T kmalloc_caches
ffffff801026adf0 T kmalloc_order_trace
ffffff801029c110 T kmem_cache_alloc_trace
ffffff80111da7a0 T kobject_del
ffffff80111da640 T kobject_put
ffffff8011aeb970 T kptr_restrict
ffffff8010153250 T ktime_get
ffffff8011dad830 T last_unloaded_module
ffffff80111d2ec0 T memcpy
ffffff80111d31c0 T memset
ffffff801196bdb0 T memstart_addr
ffffff80100b6100 T mmput
ffffff8011b03fd8 T module_mutex
ffffff8011b03fc8 T modules
ffffff801014ff54 T msleep
ffffff8011248280 T mutex_lock
ffffff8011247bb4 T mutex_unlock
ffffff8010221910 T perf_event_disable
ffffff8010221794 T perf_event_enable
ffffff80100e2ba0 T pid_nr_ns
ffffff80100e2980 T pid_task
ffffff80111ebd1c T printk
ffffff80106e5960 T put_device
ffffff80100e29d0 T put_pid
ffffff801059fb34 T refcount_dec_and_test_checked
ffffff801019cbe4 T register_kprobe
ffffff801019d5e0 T register_kretprobe
ffffff801022e300 T register_user_hw_breakpoint
ffffff80111d336c T strcmp
ffffff80105f3960 T strncpy_from_user
ffffff80111d380c T strrchr
ffffff80111e2520 T strstr
ffffff8010144540 T synchronize_rcu
ffffff8010144654 T synchronize_sched
ffffff80112607e0 T sys_call_table
ffffff80103709b0 T sysfs_remove_group
ffffff8011d23eb0 T tainted_mask
ffffff8011ad5080 T tasklist_lock
ffffff801022e324 T unregister_hw_breakpoint
ffffff801019c4f0 T unregister_kprobe
ffffff801019c550 T unregister_kretprobe
ffffff8010124f10 T up_read

SYMBOLMAP_APATCH_EOF

cat > "$DIR/symbols-droidspaces.map" <<'SYMBOLMAP_DROIDSPACES_EOF'
# earth 4.19.325-cip136-st20 DROIDSPACES build
# loader fallback only; guarded by build-id
! module_layout_crc 4a4ec870
ffffff8011213500 T __arch_copy_from_user
ffffff8011213b40 T __arch_copy_to_user
ffffff80102b7f10 T __check_object_size
ffffff801029e580 T __kmalloc
ffffff80105c14a0 T __list_add_valid
ffffff80105c1550 T __list_del_entry_valid
ffffff80100b6870 T __put_task_struct
ffffff80102c4680 T __register_chrdev
ffffff80100b9f70 T __stack_chk_fail
ffffff80119b7488 T __stack_chk_guard
ffffff80100e3d40 T __task_pid_nr_ns
ffffff80102c4634 T __unregister_chrdev
ffffff8011290890 T _raw_spin_lock_irq
ffffff8011290800 T _raw_spin_lock_irqsave
ffffff8011290b04 T _raw_spin_unlock_irq
ffffff8011290ac0 T _raw_spin_unlock_irqrestore
ffffff8011291184 T _raw_write_lock_irqsave
ffffff8011290e50 T _raw_write_unlock_irqrestore
ffffff801027db40 T access_process_vm
ffffff8011d78a60 T arm64_const_caps_ready
ffffff8010700ab4 T class_for_each_device
ffffff8011d78670 T cpu_hwcap_keys
ffffff8011d7dfc8 T dmesg_restrict
ffffff80101312a0 T do_syslog
ffffff801128d660 T down_read
ffffff80100e3cc4 T find_get_pid
ffffff80100e3ad0 T find_pid_ns
ffffff80106f8280 T get_device
ffffff80100e3ba0 T get_pid_task
ffffff80100b53b4 T get_task_mm
ffffff8011b6b4a8 T init_mm
ffffff8011b4a988 T init_pid_ns
ffffff8011b3da80 T init_task
ffffff8011c48e80 T input_class
ffffff8010c7ec40 T input_event
ffffff8011b26980 T jiffies
ffffff8010175190 T kallsyms_lookup_name
ffffff8010175330 T kallsyms_lookup_size_offset
ffffff801029c904 T kfree
ffffff80119b76f8 T kmalloc_caches
ffffff801026c5d0 T kmalloc_order_trace
ffffff801029e8f0 T kmem_cache_alloc_trace
ffffff801121b9a0 T kobject_del
ffffff801121b840 T kobject_put
ffffff8011b3d368 T kptr_restrict
ffffff8010155160 T ktime_get
ffffff8011e02930 T last_unloaded_module
ffffff80112140c0 T memcpy
ffffff80112143c0 T memset
ffffff80119b7570 T memstart_addr
ffffff80100b6100 T mmput
ffffff8011b55e18 T module_mutex
ffffff8011b55e08 T modules
ffffff8010151e64 T msleep
ffffff801128c480 T mutex_lock
ffffff801128bdb4 T mutex_unlock
ffffff8010222ef0 T perf_event_disable
ffffff8010222d74 T perf_event_enable
ffffff80100e3c10 T pid_nr_ns
ffffff80100e39f0 T pid_task
ffffff801122ef1c T printk
ffffff80106f82b0 T put_device
ffffff80100e3a40 T put_pid
ffffff80105b3484 T refcount_dec_and_test_checked
ffffff801019e184 T register_kprobe
ffffff801019eb80 T register_kretprobe
ffffff801022f8d0 T register_user_hw_breakpoint
ffffff801121456c T strcmp
ffffff80106072b0 T strncpy_from_user
ffffff8011214a0c T strrchr
ffffff8011224720 T strstr
ffffff8010146440 T synchronize_rcu
ffffff8010146554 T synchronize_sched
ffffff80112a07e0 T sys_call_table
ffffff8010374240 T sysfs_remove_group
ffffff8011d78eb0 T tainted_mask
ffffff8011b25080 T tasklist_lock
ffffff801022f8f4 T unregister_hw_breakpoint
ffffff801019da90 T unregister_kprobe
ffffff801019daf0 T unregister_kretprobe
ffffff8010126e10 T up_read

SYMBOLMAP_DROIDSPACES_EOF

cat > /data/local/tmp/uninstall-nb9qx.sh <<'UNINSTALL_EOF'
#!/system/bin/sh
# SPDX-License-Identifier: MIT
# Safe unload for both driver families (RT/NB9 and QX).
# Usage: sh uninstall-nb9qx.sh [rt|qx|all]
set +e

WHICH="${1:-all}"
QXDIR=/data/local/tmp/qx
RTDIR=/data/local/tmp/nb9

say() { echo "[uninstall] $*"; }

kill_qx_helper() {
	if [ -f "$QXDIR/qxd.pid" ]; then
		PID=$(cat "$QXDIR/qxd.pid" 2>/dev/null)
		[ -n "$PID" ] && kill "$PID" 2>/dev/null
		sleep 1
		[ -n "$PID" ] && kill -9 "$PID" 2>/dev/null
	fi
	if [ -f "$QXDIR/daemon_name" ]; then
		NAME=$(cat "$QXDIR/daemon_name" 2>/dev/null)
		[ -n "$NAME" ] && rm -f "/data/$NAME" 2>/dev/null
	fi
}

loaded() { grep -q "^$1 " /proc/modules 2>/dev/null; }

# Built-in drivers cannot be removed at runtime; the boot image has to be
# replaced.  These flags let the final message stay honest.
QX_BUILTIN=0
RT_BUILTIN=0

do_qx() {
	# The char device is held open by the helper, so stop it first or
	# delete_module returns EBUSY.
	kill_qx_helper
	if loaded qx; then
		say "unloading qx"
		"$QXDIR/loader" -u qx || say "qx unload failed (busy?)"
	fi
	rm -f /dev/.qxnode
	if ! loaded qx && \
	   [ -n "$(awk '$2 == "qx" { print $1; exit }' /proc/devices 2>/dev/null)" ]; then
		QX_BUILTIN=1
	fi
}

do_rt() {
	if loaded nb9; then
		say "unloading nb9"
		"$RTDIR/loader" -u nb9 || say "nb9 unload failed"
	else
		# BYPASS removes nb9 from /proc/modules.  loader -u still
		# reaches it through the sys_call_table hook: on ENOENT it
		# sends command 632 to re-link the module, then retries.
		"$RTDIR/loader" -u nb9 >/dev/null 2>&1
	fi
	if ! loaded nb9 && [ -x "$RTDIR/loader" ] && \
	   "$RTDIR/loader" --probe-rt >/dev/null 2>&1; then
		RT_BUILTIN=1
	fi
}

case "$WHICH" in
	qx)  do_qx ;;
	rt)  do_rt ;;
	all) do_qx; do_rt ;;
	*)   echo "usage: $0 [rt|qx|all]" >&2; exit 2 ;;
esac

if [ "$QX_BUILTIN" = "1" ] || [ "$RT_BUILTIN" = "1" ]; then
	say "the driver is built into the running kernel and cannot be unloaded"
	say "the helper process was stopped; QX is unavailable until it is started"
	say "to remove it completely, flash the driverless boot image (02/03)"
	# Keep the loader/ko files: the QX helper can be restarted, and the
	# loadable module can still be used on a driverless kernel.
	exit 1
fi

# If the modules really went away, drop the userspace files.  If not,
# keep them so the user can retry or reboot.
if ! loaded qx && ! loaded nb9; then
	rm -rf "$QXDIR" "$RTDIR" /data/local/tmp/.nb9-rt /data/local/tmp/.nb9-qx
	say "modules unloaded, helper files removed"
else
	say "one or more modules are still loaded; files kept"
	say "reboot to guarantee a clean state"
	exit 1
fi

UNINSTALL_EOF
chmod 755 /data/local/tmp/uninstall-nb9qx.sh

# kallsyms must show real addresses to root for the loader.  Save the old
# value and put it back on exit: leaving kptr_restrict at 0 hands every
# unprivileged process readable kernel pointers for the whole uptime.
KPTR_OLD=
if [ -r /proc/sys/kernel/kptr_restrict ]; then
	KPTR_OLD=$(cat /proc/sys/kernel/kptr_restrict 2>/dev/null)
fi
restore_kptr() {
	if [ -n "$KPTR_OLD" ]; then
		echo "$KPTR_OLD" > /proc/sys/kernel/kptr_restrict 2>/dev/null
	fi
}
trap restore_kptr EXIT
if [ -w /proc/sys/kernel/kptr_restrict ]; then
	echo 0 > /proc/sys/kernel/kptr_restrict 2>/dev/null || true
fi

MAPARG=
if [ -r /sys/kernel/notes ]; then
	LIVE_ID=$(od -An -tx1 -v /sys/kernel/notes 2>/dev/null | tr -d ' \n')
	case "$LIVE_ID" in
	*e8589864ed05e8f7f5b44ed2e93429b39ecd694c*)
		MAPARG="--fallback $DIR/symbols-apatch.map"
		;;
	*ad0a2be78063bf4aa323253bfc854f8ba76e5ba5*)
		MAPARG="--fallback $DIR/symbols-droidspaces.map"
		;;
	esac
fi

# The RT family owns sys_call_table[__NR_ioctl]; never run both.
if [ -f /data/local/tmp/nb9/kind ]; then
	"$DIR/loader" -u nb9 >/dev/null 2>&1 || true
	rm -f /data/local/tmp/nb9/kind
fi

# Re-load cleanly if a previous instance is still around.
if [ -f "$DIR/qxd.pid" ]; then
	kill "$(cat "$DIR/qxd.pid")" 2>/dev/null || true
	sleep 1
fi
if [ -f "$DIR/daemon_name" ]; then
	rm -f "/data/$(cat "$DIR/daemon_name")" 2>/dev/null || true
fi
"$DIR/loader" -u qx >/dev/null 2>&1 || true

# register_chrdev() shows up in /proc/devices as "<major> qx".  If it is
# already there after unloading qx.ko, the image has the driver built in.
MAJOR=$(awk '$2 == "qx" { print $1; exit }' /proc/devices)

load_qx() {
	"$DIR/loader" $MAPARG "$DIR/$MOD.ko" && return 0
	OLD=$(getenforce 2>/dev/null)
	[ "$OLD" = "Enforcing" ] || return 1
	setenforce 0 2>/dev/null || return 1
	say "retrying with SELinux permissive"
	if "$DIR/loader" $MAPARG "$DIR/$MOD.ko"; then
		setenforce 1 2>/dev/null
		return 0
	fi
	setenforce 1 2>/dev/null
	return 1
}

if [ -n "$MAJOR" ]; then
	if grep -q '^qx ' /proc/modules 2>/dev/null; then
		# The old qx.ko could not be removed (still open).  Reuse it
		# instead of registering a second "qx" major.
		say "qx module is still loaded; reusing it"
		BUILTIN=0
	else
		say "QX char device already provided by the running kernel"
		BUILTIN=1
	fi
else
	say "loading $KIND"
	load_qx || die "load failed (see loader output: SELinux, kptr_restrict or vermagic)"
	MAJOR=$(awk '$2 == "qx" { print $1; exit }' /proc/devices)
	BUILTIN=0
fi
[ -n "$MAJOR" ] || die "kernel did not register the qx device"

NODE=/dev/.qxnode
rm -f "$NODE"
mknod "$NODE" c "$MAJOR" 0 || die "mknod failed"
chmod 600 "$NODE"

# Six lowercase letters, exactly what the QX client looks for in
# /proc/*/exe ("/data/[a-z]{6} (deleted)").
NAME=$(head -c 4096 /dev/urandom | tr -dc 'a-z' | head -c 6)
[ ${#NAME} -eq 6 ] || NAME=qxdrvz
cp "$DIR/qxd" "/data/$NAME"
chmod 755 "/data/$NAME"
"/data/$NAME" "$NODE" &
DPID=$!
echo "$DPID" > "$DIR/qxd.pid"
echo "$NAME" > "$DIR/daemon_name"
rm -f "/data/$NAME"
if [ "$BUILTIN" = "1" ]; then
	echo "$KIND (built-in, major $MAJOR, helper pid $DPID)" > "$DIR/kind"
else
	echo "$KIND (major $MAJOR, helper pid $DPID)" > "$DIR/kind"
fi

sleep 1
if ! kill -0 "$DPID" 2>/dev/null; then
	die "qxd helper died; the QX client cannot discover the driver"
fi

say "done. unload with: sh /data/local/tmp/uninstall-nb9qx.sh"
exit 0
ELF          ·    à@     @       à          @ 8  @                   @       @     h      h                   è      èA     èA             Ø @                         @      @     $       $              Qåtd                                                           GNU L€¥`/~™µˆ$l»“©±[¯üZ €Òhb8$hb8ƒ  4B ‘ k`ÿÿT` KÀ_Öá ª€Ò`€’ €Ò €Ò €Ò €Ò  ÔÀ_Öã ªâª€Òáª@ €Ò €Ò €Ò €Ò  ÔÀ_Ö €Ò@  µôÿÿha8Âÿÿ4! ‘ûÿÿ@  ´øÿÿÀ_Öı{¾©! €Òı ‘à 9à ‘çÿÿ—ı{Â¨À_Öı{½©  ñ¤€Úı ‘j  T €Ròÿÿ—çc ‘ €ÒD€ÒÃÄš  b˜›BÀ "h'8âª! ‘æª_$ ñèşÿT|@“à ‹Æ Ñ ğ_8àÿÿ—†ÿÿ5ı{Ã¨À_Öı{½©å ª Rı ‘âc ‘  °„à‘à3 yàª€R£$Ášc@’! QB ‘ƒhc8C 9? 1!ÿÿTA€Òµÿÿ—ı{Ã¨À_Ö¨€Ò |@“ €Ò €Ò €Ò €Ò €Ò  Ô   ã ª €Ò@hf8à  5a ‹B Ñ ë£  T  €ÒJ  Æ ‘÷ÿÿåª  @9( q€  T¥ ‘? ëaÿÿT` @9€ q` T  €Òd @9‡À Qè % qè  Tä|@“€ ªc ‘øÿÿc ‘òÿÿ‡„Qç ÿ qˆ  T„\Q„|@“õÿÿ‡Qç ÿ qh  T„Ü QùÿÿŸ€ qA  Tc ‘d @9¤  4g@9ÿ€ qa Tc ‘€  ´¤ ËŸ ë" T? ëI  T¥ ‘ãªÆÿÿŸ€ qÁşÿTc ‘ôÿÿghd8„ ‘Hhd8kaşÿTŸ ëAÿÿTchf8€ q   Tc$ Qc  qHıÿTÀ_Ö €Òõÿÿı{¿©ëªêªı ‘Fÿÿ—æ ª`ø· €Òàªa‹BËè€Ò €Ò €Ò €Ò  Ôé ª  ñJ T(€Òàª €Ò €Ò  Ôæ	ªàªı{Á¨À_Ö€  Tç  ‹_ë(ıÿTàª(€Ò €Ò €Ò €Ò €Ò €Ò  Ôæªğÿÿı{º©é ª  °ı ‘  °Œí‘­ù‘% €RŠ  °óS©õ[©+…@ø÷ ù¿ kk T‡  °í ?‘ @¹  4   ° È	‘ÿÿ—  ñ¢á ‘æ ª	 Ÿš  €Òh"8  ‘ ñ¡ÿÿTà	ª¨€ÒAM€Ò €Ò €Ò €Ò  Ôç ªß ñÍ  T(€Òà	ª €Ò €Ò  Ôÿ  ñàŸGÿÿ—§|}“áª¨ &igøàªáşÿ—   4áªàªİşÿ—  5å*k  T'‹à@ù@õù¥ Êÿÿ  °àª!‘Ğşÿ—À  4  °àª!(‘Ëşÿ—   5@¡?‘! €R ¹ñÿÿ  °àª!P‘Âşÿ—À  4  °àª!\‘½şÿ—   5@¡?‘! €R ¹ãÿÿ  °àª!ˆ‘´şÿ—À  4  °àª!”‘¯şÿ—   5@¡?‘! €R ¹Õÿÿ  °àª!´‘¦şÿ—À  4  °àª!À‘¡şÿ—   5@¡?‘! €R ¹Çÿÿ  °àª!è‘˜şÿ—  5å*kí÷ÿT'‹@¡?‘á@ù ùºÿÿ  °àª!	‘‹şÿ—  5å*kMöÿT'‹B¡?‘ã@ùC ù­ÿÿ  °àª!8	‘~şÿ—À  4  °àª!D	‘yşÿ—  5å*kôÿT'‹B¡?‘ã@ùC ù›ÿÿÂ @9_´ q€  TB¡?‘F ù•ÿÿ   ° h	‘ƒşÿ—àªˆşÿ—@€R‰şÿ—@ €RzÿÿàôGù` ´¡@¹
@Ò	 ÒH€Ò?  q €ÒA‰š €Ò €Ò €Ò  Ôæ ª ± TàôGù  °!ğ	‘Mşÿ—  4¨€Ò  €ÒO€Ò €Ò €Ò €Ò  Ô @¹H€Ò  qA‰šàôGù  Ôæ ªéôGùæø¶   °  
‘Uşÿ—àôGùZşÿ—   ° \
‘Pşÿ—àË`şÿ—@€RVşÿ—  €RGÿÿ   ° ˆ
‘Gşÿ—à	ªLşÿ—@€RMşÿ—  €R>ÿÿ @ù   µ   ° Ğ
‘<şÿ—½ÿÿ @ù`  µ   ° °‘#şÿ—æ ª@ø¶|@“Àø6   ° Ø‘ßÿÿ ‹¢] ù_ 	ë¨ Tá ‹àªBËè€Ò €Ò €Ò €Ò  Ô  ñËıÿT¡]@ù!şÿT ]@ù(€Ò €Ò €Ò €Ò €Ò €Òÿh 8àª  Ô  €Ràÿÿ‡  Ğ €Òçğ‘é_²êc@²àÿÿ²]@ù²  µ   ° T‘şÿ—¼ÿÿ¯@¹ 4   ° À‘şÿ—àªşÿ—@€Rşÿ—³@ùó ´  Ğ,ğ‘áªàª Ò™şÿ—æ ª  ñM T  ° ‹áª!‘ €R a ùÿ ë( T„  4  €R®e ù Ñ ¹/ 4   ° l‘ãıÿ—àªóıÿ—@€Réıÿ— Ñ@¹  4   ° à‘Úıÿ— e@ùşÿ—@€Ràıÿ—®@ùŒ ĞŒñ‘@ Òáªàªrşÿ—é ª`ø¶   ° à‘Êıÿ—àªÏıÿ—   ° |
‘Åıÿ—à	Ëuÿÿãª` @9( q€  Tc ‘ÿ ëaÿÿT` ËH ñ T  @9„ q¡ T! ‘? ë¢  T  @9€ qIz@ÿÿT  €Ò"h`8  ‘i`8¿ k TD ñAÿÿT"D@9_€ qàŸ_$ qâŸ  *à 4!D ‘ ë‰ T" @9_€ qDIz  T
 €R €Ò" @9IÀ Q+ % q T"}@“! ‘Eª* €R ëÈşÿTîªä *ÿ ëI  Tc ‘áª™ÿÿ! ‘åÿÿI„Q) ? qˆ  TB\QB|@“ìÿÿIQ) ? qh  TBÜ Qùÿÿ_ qÎ…š„ €éÿÿóÿ4   ° T‘nıÿ—àªsıÿ—”ÿÿá#‘  €Òh!8  ‘` ñ¡ÿÿT?ı ñM T@¹à¯ˆÒ€É¨ò?  ëÁ T€@9 qa T€@¹ ÀmÑ  ñá T‡@ù§ ´y@ya 4€u@y  4  ›+<@’? ë£ T€}@y‡‹?  k	 T <zÓà  ‹¨A©?ëc T Ë_ ë T  °æª!4‘ €ÒÀ @¹_ ëi T  ‹€ ‹ıÿ—à 5Å¸A©  Ñ? ë T„y@yâªƒy@y €Ò? ëÃ T €Ò €Ò
 €ÒB  ¥ ‘Æ ‘ëıÿTòÿÿ Ëß ëèıÿT«Ñ@¹  °ªe@ù…‹!`‘ €Ò €Ò‘ßë‚ T†üÿ´oüÿ4+ 4   ° à‘ıÿ—à
ª<ıÿ—@€Rıÿ—Úÿÿ   ‘íüÿ—@ 5k 4  €ÒpSB%Âš¢h 8  ‘  ñaÿÿTÆ ‘¥ ‘åÿÿ¿  9üÿÿ   ° ˜‘øüÿ—êÿÿàªB ‘E@\¸¿ qA T@ù
@ùn  ´@ù.Îš (@¹ k‚ T |zÓà  ‹@ù_ ñd@úÀ T® ´ €ÒÀ) ›? ë# T•  Ğ  °Š
‹µò‘Ö–‘ €Ò×€@@yâ'@ùà 5A@¹¡ 4aB!‹‹‹€ia8  4@@9A ‘á' ù |S q` Tâªáªàªıÿ—æ ªà µ€  ĞT@ùá  ´âª€  Ğ ğ‘	ıÿ—æ ªÀ µà/@ù  ‘à/ ù 4   ° X‘³üÿ—àª¸üÿ—@€R¹üÿ—” ‘Ja ‘ßëúÿT   °  ‘¨üÿ—ë+@ùàª·üÿ—   ° ‘¢üÿ—à'@ù²üÿ—   ° ‘üÿ—ê/@ùà
ª¬üÿ—@€R¢üÿ—j µ 	@¹  4   ° ô‘’üÿ—Oşÿ! ‘bÿÿ €Ò§ÿÿ €R@ 9à+@ù_ 9W y  ‘F ùà+ ùÏúÿ4àª‚üÿ—àª‡üÿ—   ° D‘}üÿ—àª©üÿ—Êÿÿ €’   ° 4‘vüÿ—àª†üÿ—   ° Ì‘işÿ& €’÷ÿÿF €’õÿÿ«  µ    À‘iüÿ—Òÿÿ    „‘üÿÿÊ  ´ @¹€  5    l‘Wşÿ 4    ‘[üÿ—à	ªküÿ—@€Raüÿ—‹  k¡?‘a@ùá ´€Ò`€’"H€Òƒ4€Ò €Ò €Ò  Ôæ ª ø· €Ò?ëI Tàª‹"Ë€Ò €Ò €Ò €Ò  Ôê ª  ñÊ T(€Òàª €Ò €Ò  Ôæ
ªß  ñ ¡Fúg@ù  T    è‘/üÿ—àª4üÿ—    |
‘*üÿ—ß  ñÀ¤†ÚÙıÿa Tàª(€Ò €Ò €Ò €Ò €Ò €Ò  Ôæªçÿÿç  ‹Òÿÿ    @‘üÿ—àªĞıÿàªá	ª(€Ò   €ÒBÔ‘ €Ò €Ò  Ôé ª@ø¶    |‘üÿ—à	Ëüÿ—@€Rüÿ—? ±  T    ğ‘öıÿ?! ±!¶ÿT    $‘ñıÿ    „‘dÿÿà ‘Áüÿ—   Ô/proc/kallsyms -u --unload -n --dry-run -p --probe-rt -f --force -v --verbose --symmap --fallback -o --output loader: unknown option  /dev/null nb9 loader: delete_module( ) failed:  loader: unloaded  usage: loader [-v] [-n] [-o OUT.ko] module.ko
       loader [-f] -u NAME
       loader -p            (RT driver already active?)
 loader: cannot read kallsyms:  loader: kallsyms is empty
 loader: kallsyms bytes:  module_layout_crc loader: fallback map bytes:  loader: module_layout crc =  loader: fallback map unavailable:  loader: cannot read  __versions module_layout loader: neutralized module_layout version entry   unresolved:     loader: symbols patched= /  missing= loader: not a usable aarch64 .ko ( loader: kallsyms addresses look hidden (all zero).
loader: as root run: echo 0 > /proc/sys/kernel/kptr_restrict
 loader: note: some symbols were not found in kallsyms; the kernel will try to resolve them
 loader: dry run, not loading
 loader: refusing to load with unresolved symbols (use -f to try anyway)
 loader: image bytes:  loader: cannot write  loader: wrote  loader: init_module failed:  loader: EPERM - need root + SELinux permissive (or a module-loading domain)
 loader: ENOEXEC - vermagic/module_layout mismatch; rebuild the .ko against this kernel
 loader: module loaded
 0123456789abcdef               zR x       êÿÿ$          ,   (êÿÿ$          @   8êÿÿ(          T   Lêÿÿ          h   Têÿÿ          |   Lêÿÿ     A FŞİ       œ   Lêÿÿp    A0ZŞİ       ¼   œêÿÿX    A0TŞİ       Ü   Ôêÿÿ$          ğ   äêÿÿX           (ìÿÿ¨    AZ
Şİ A    $  °ìÿÿø   A`L“
”	•–—    H  „ùÿÿ       GCC: (Ubuntu 11.4.0-1ubuntu1~22.04.3) 11.4.0  .shstrtab .note.gnu.build-id .text .rodata .eh_frame .bss .comment                                                                                      @            $                                           D@     D      ¨                             $             ì@     ì                                   ,             @           X                             6             èA     è      Ø @                           ;      0               h      -                                                   •      D                              ELF          ·                    øÆ          @     @            GNU VxP@šÊ¸sE`u5¥ù<İ         Linux           ÿCÑ  !  ‘ı{©ıÃ‘" @ùâ— ù €ÒÀ ´÷c©÷ ª A8Õ4@¹@ù¢¨6àŞ@“  Š ` ±áƒš 0ŸÚ úà‡Ÿš@ ´óS© A8Õõ[©ùk©úŞ@“AŠûs©âªá ù @ù_  êáŸšŸ"Õ€ÒàC ‘   ”õ ª€
 µó@ùó ´ö£ ‘ €Ò €Ràª   ”áªàªâ€Ò   ” 	ø·à£@9` 4á€Ràª   ”  ñØ€šà@¹   ”û ª  ´   ”ù ª  ´€‘àª   ”3@ùS ´ €R  õªs
@ù“ ´`R@ù ÿÿ´ @ùáª@ùàª   ”   4àªáª   ”`şÿ5`N@ùa@ù   ´ ÌtÓ?  ë£ıÿT!  Ë? ë” Rà'Ÿ *Ôüÿ5s
@ù4 €RÓüÿµàª   ”àª   ”àª   ”4 4A8ÕC4@¹ä@ùõ ùàªA@ùc¨6 ` ±áƒš 0ŸÚ úà‡ŸšÀ µóST©õ[U©ùkW©ûsX© €’÷cV©  ã—@ù" @ùc ë €Òá Tı{S©ÿC‘À_Ö @ùàª_ r`ğÿT€ÿÿ@ @ù r€—š ` ±áƒš 0ŸÚ úà‡Ÿš€üÿ´ A8Õâ@ù@ù_ !êàŸšŸ"Õ€ÒáC ‘   ”@ûÿµóST©õ[U©÷cV©ùkW©ûsX©Úÿÿàª   ”àª   ”àª   ”  €’óÿÿóST©õ[U©÷cV©ùkW©ûsX© €’Ëÿÿ@ €’êÿÿàª   ”@ €’æÿÿóS©õ[©÷c©ùk©ûs©   ”ı{¼©ı ‘óS©ó*õ[©÷ ù÷ª/  .      €R´ ‘Ÿ ¸€@9 rÁ T  Ö ‘àª   ” qÀ
 T	 TB qà
 T‰ TF q  TJ q Tàª   ”ó ªàª   ”9  8    €Rà KŸ ¸àªóSA©õ[B©÷@ùı{Ä¨À_Ö qà	 Ti T q 
 T   ”ó ªìÿÿ  ¢ ‘[  ôªÓÿÿ q  T
 q Tâª €R  €R   ”ó ªİÿÿ" q` T& q¡ Tàª €R   ”ó ªÔÿÿ q €’Ÿšàª   ”	  Ğÿÿ qa Tàª €R   ”ó ªÆÿÿ  €R£ ‘;  àªóSA©õ[B©÷@ùı{Ä¨À_Öâª €R  €R   ”ó ª·ÿÿàª   ”ó ª³ÿÿ €R  €R €Ò   ”®ÿÿàª €R   ”ó ª©ÿÿàª €R   ”ó ª¤ÿÿàª   ”ó ª ÿÿ   ”ó ªÿÿ      €Rà KŸ ¸S€’Ôÿÿ£ ‘  €R  S€’Ïÿÿ€’ÿÿQ €ù@|_ˆ  @|ˆ¡ÿÿ5¡ÿÿq €ùa|_ˆ!  Ka|ˆ¢ÿÿ5Áÿÿq €ùa|_ˆ!  Ka|ˆ¢ÿÿ5ëÿÿ Õ Õ Õ  ´ı{»©ı ‘õ[©ÌAù• ´ …Ò÷c©· ‹àªóS©óª   ”ö ª¡ê@ù! ‘¡ê ùÓ ´ù# ù`@ù î ù îh¹| q­ T´êh¹A8Õ ™~@“àk8Ï4‹!   8‹ D€Z ê(¹¸‹@ÈE¹ ë¹ @ù ûù   ” ÿù%€R¥‚‘ €Ò‚V!›B ‘ ÕdjcøDh#ø¤h#øc  ‘àñaÿÿT#‹ b‘d~@ù#‹"€Ò£‹a ‘d|ùd‚@ùd€ùd†@ùd„ù   ” â@9  4¢>@¹_  qÍ T£‘¤¢‘  €Ò Õax`¸?x qˆ  T‚x`øbÚ!ø¢>@¹  ‘_  kÿÿT F@9@ 4 ’A¹ qá T ÆA¹ q‰ T0 q¥2‘§B‘¦R‘€R@ €Ò¡x`¸?x qÈ  TÃx`¸äx`¸ q  TdZ!ø  ‘_  kÈşÿT Õ¡@ùàª   ”ù#@ùàªáª   ”óSA©÷cC©õ[B©ı{Å¨À_Ö   î(¹šÿÿ¿î ùôÿÿÀ_Ö!|}Ó$h3¸èÿÿÿƒÑ  !  ‘ı{©ı‘óS	©ó ª  @ùà? ù  €Òt"@¹ € Q? q¨ T €RàC ‘€Ò   ”¡ €Òô? ¹`@ùÀòá ù„ €Òà# ùŸ qÀ  T`&@¹ €R  q |@“åÃ@9 €Rc@ù¥  *  âª!  ‘à# ‘åÃ 9ä' ù   ”@±È  T` ù   ”! €R  €RaJ 9  ã?@ù" @ùc ë €Ò¡  Tı{H©óSI©ÿƒ‘À_Ö   ” ÕÿCÑ*€Òı{©ıƒ‘óS©óª  õÃ ù!  ‘ô ª  @ùà¯ ù  €Ò €Rà# ‘   ”bb@9…Ò•‹a@¹_  q@€RíŸ?  kbbB9!Ğ€c@¹?  q$ Ÿ_  qìŸ  kcĞ€ä ¹h&C©  qè'©c Ÿî3‘h&B©í# 9d–D©ì' 9fE©è'©a"‘ä—©€Òàã‘æŸ©j®F©ã‹ ¹h¦G©ã ‘fH©dJ©l6K©Ì5©p"@ùd”©ob@ùğ ùê¯©è§©æŸ©ïÃ
ø   ”àª   ”*€Òó ªá# ‘€â ‘   ”áªàª   ”   â¯@ù @ùB ë €ÒÁ  Tı{V©óSW©õÃ@ùÿC‘À_Ö   ”  †  ‘B c „ @ùŸ ë¡  T  „ @ùŸ ëà T…@¹¿  kaÿÿT…@ù¿ ëÿÿT…@@9¿ k¡şÿT…D@9¿ kAşÿTàªÀ_Ö €ÒàªÀ_Öı{º©  q$È@úı ‘óS©´€’  Tó *@ Qõ[©´€’ö* qÉ  Tõ[B©àªóSA©ı{Æ¨À_Ö÷c©õªø*ùk©š ûs©» _ qa T?@ò  TàªóSA©õ[B©÷cC©ùkD©ûsE©ı{Æ¨À_Öà*T €’   ”ù ª€şÿ´RB €R r …Ò   ”ô ª@ ´@ 9  ” ù— ‘” ùàB ‘›F 9“ ¹• ù–b)™ ùŸò(¹   ”ƒ@ù ë¡  T   c @ù ë  Tf@¹kaÿÿT`@ù¿ ëÿÿT`@@9 k¡şÿT`D@9 kAşÿT ´àB ‘   ”àª   ”àª€’   ”àªóSA©õ[B©÷cC©ùkD©ûsE©ı{Æ¨À_Öó@ùâªàªáª   ” r€  T—N ©ô ùt ùàB ‘   ”õ[B©÷cC©ùkD©ûsE©ÿÿàªt€’   ”õ[B©÷cC©ùkD©ûsE©•ÿÿÀ ´ı{¾©ı ‘óS©  ” ‘ó ª€B ‘   ”àª   ” r€  Ta@©  ù  ù`@ùs ùs ù   ´   ”`@ù   ” ù`@ù   ” ù    @ù? ë  T€B ‘   ”àª   ”óSA©ı{Â¨À_Ö  ù€B ‘   ”àª   ”óSA©ı{Â¨À_ÖÀ_Ö Õ` ´ı{¾©ı ‘ó ùó ª@ù¡  µšşÿ—ó@ùı{Â¨À_Öàª   ”! €RaJ 9  €Ró@ùı{Â¨À_Ö  €À_Ö  ´ı{¾©ı ‘ó ùó ª @ù@  ´   ”J 9  €Ró@ùı{Â¨À_Ö  €À_Öı{º©ı ‘óS©  ùk©z ‘õ[©VC ‘5 û+ ù àª   ”t@ù“@ùŸë  T €Ò÷c©@€Òàª¹Õûò¸Õûò    àªôªs@ù ë` TB@9? k!ÿÿTF@9? kÁşÿT   ” r€  T@©  ù  ù™b ©àª   ”€@ù€  ´   ”€@ù   ”€@ù   ”à@ù ë` Tàª   ”àª   ”àªôªs@ù ëáûÿT÷cC©@C ‘   ”óSA©õ[B©ùkD©û+@ùı{Æ¨À_Öàªÿ ù   ”àª   ”íÿÿ Õ  ñ$@úA  TÀ_Öı{¿©ı ‘fşÿ—ı{Á¨À_Öı{¹©ı ‘õ[©õ*öª÷c©÷* ã©E  ´¿  ¹à3@ù  ñä@z- TóS©  t ‘€B ‘   ”s@ùë¡  T  s@ùë` T`@¹¿ kaÿÿT`@ùß ëÿÿT`B@9 k¡şÿTùk©ûs©`F@9` 4s@ùùkD©ûsE©ëáıÿT€B ‘   ”  €’óSA©o  Ó ´ …Ò| ‹àª   ”vîh¹€Rxêh¹ßkÖÒ—ßkÕÒ•–
 4 ~@“%€Ò|×› |›¡
 µ€R	 r   ”ù ª 
 ´ß qm T ƒ :c ‘  K €Rö k  Ö €€ÒD–Z Õ`"€Òá k  ! { DZàª&|@“ÃÌ!‹!`7›Ã‹a‹c‹fèC¹F=)føAùFøcüAùCƒøZ£‘   ”¿k,ıÿT%€Ràª   ”³~3›€B ‘   ”àªáª" €R   ” A8Õ4@¹@ùB¨6â3@ù@Ü@“  Š  «áƒš 0ŸÚ úà‡Ÿš` µ³ µàª   ”á7@ù  €ÒA ´5  ¹óSA©õ[B©÷cC©ùkD©ûsE©ı{Ç¨À_Ö€R %€Ò	 r   ”ù ª` µàª   ”€B ‘   ”óSA©`€’ùkD©ûsE©õ[B©÷cC©ı{Ç¨À_Ö @ùà3@ù_ rúÿT  «áƒš 0ŸÚ úà‡Ÿšàúÿ´ã3@ù A8Õ@ùaÜ@“! Š? "ê` ŸšŸ"Õâªáª   ”ó ªÊÿÿóSA©õ[B©÷cC©ùkD©ûsE©ı{Ç¨À_Öàª   ”€B ‘   ”¿ÿÿ €’Øÿÿàª   ” €’óSA©ùkD©ûsE©ÑÿÿùkD©ûsE©[ÿÿÿCÑ  B  ‘ı{©ıÃ‘C @ùã· ù €Òà ´óÃ ù3 A8Õ#4@¹"@ùc¨6Ü@“!  Š! ±âƒ‚š!0ŸÚ? úá‡Ÿš¡
 ´Ü@“A8ÕB  Š#@ù_ #ê ŸšŸ"Õ-€Òà ‘   ”@	 µà@¹  qM	 Tá@ù	 ´³ 4ã@ùâ² ëa T?@ò! T  E  ‘B @ù_ ë¡  T@  B @ù_ ë  TC@¹ kaÿÿTC@ù? ëÿÿTC@@9 k¡şÿTCD@9cşÿ5‚ ´àªá ‘Kıÿ—óÃ@ù  €Ò  ã·@ù" @ùc ë €Ò! Tı{W©ÿC‘À_Ö# @ùá ª r ÷ÿTºÿÿâ@¹ƒ €RS  5ã@¹ä* €R   ”â ª@±H T  €ÒBüÿµóÃ@ùåÿÿ  E  ‘B @ù_ ëáùÿTâ@¹ïÿÿ €’óÃ@ùÛÿÿóÃ@ù €’ØÿÿóÃ@ùÖÿÿâ@¹ƒ €RåÿÿóÃ ù   ”ÿCÑ  B  ‘ı{©ıÃ‘C @ùã· ù €Ò@ ´óS©4 A8Õ#4@¹"@ùã¨6Ü@“!  Š! ±âƒ‚š!0ŸÚ? úá‡Ÿš ´Ü@“A8ÕB  Š#@ù_ #ê ŸšŸ"Õ-€Òà ‘   ” 
 µà@¹  q­
 Tá@ùa
 ´ô 4ã@¹ qá	 T?@ò¡	 T  E  ‘S @ùâ*ë¡  T+  s@ùë€ Tb@¹ kaÿÿTb@ù? ëÿÿTbB@9_ k¡şÿTbF@9bşÿ5 ´àªá ‘Óüÿ—`@ù  µàªüÿ—óSX© |@“  ã·@ù" @ùc ë €Ò¡ Tı{W©ÿC‘À_Ö# @ùá ª r ÷ÿT¶ÿÿâ@¹ƒ €RT  5ã@¹ä* €R   ”ó ª@±( T  €’ÓûÿµóSX©åÿÿ   ”! €RaJ 9  €ÒóSX©ßÿÿ  E  ‘S @ùë¡øÿTâ@¹ã@¹éÿÿ €’óSX©ÔÿÿóSX© €’ÑÿÿóSX©ÏÿÿóS©   ”ÿCÑ  B  ‘ı{©ıÃ‘C @ùã· ù €Ò`	 ´óS©4 A8Õ#4@¹"@ù£¨6Ü@“!  Š! ±âƒ‚š!0ŸÚ? úá‡ŸšA ´Ü@“A8ÕB  Š#@ù_ #ê ŸšŸ"Õ-€Òà ‘   ”à µ     ‘â@¹ @ùã@ùë¡  T  s@ùë€ T`@¹_  kaÿÿT`@ù  ëÿÿT`B@9 k¡şÿT`F@9`şÿ5 ´`@ù@  ´   ”J 9  €ÒóSX©  ã·@ù" @ùc ë €Ò! Tı{W©ÿC‘À_Ö  €’óSX©õÿÿ# @ùá ª r`øÿTÀÿÿ €’óSX©íÿÿ €’ëÿÿóS©   ” ÕÿƒÑ  B  ‘ı{©ıÃ ‘óS©C @ùã ù €Òÿ ¹` ´ó ª4  A8Õ4@¹@ù¢¨6`Ş@“  Š € ±áƒš 0ŸÚ úà‡ŸšÀ ´õ[©uŞ@“A8ÕµŠÀ@ù¿ êaŸšŸ"Õ€Òà# ‘   ”  µã@ùÃ ´ä#@¹Ÿ  qm Tá@¹à*â@ùå ‘   ”ô ª  µÂ6@¹àªá@¹á' ¹Á@ù‚¨6 € ±áƒš 0ŸÚ úà‡Ÿš€  µõ[E©´€’   A8Õ@ù¿!ê`ŸšŸ"Õ€Òá# ‘   ” şÿµõ[E©   â@ù @ùB ë €Ò Tàªı{C©óSD©ÿƒ‘À_Ö @ùàª_ r`÷ÿT¸ÿÿÀ@ù r “š € ±áƒš 0ŸÚ úà‡Ÿš`ûÿ´İÿÿõ[E©´€’äÿÿõ[©   ” Õ Õ Õı{¾©ı ‘ó ù  qÍ T   ”ó ª` ´ €R   ”á ªàªóª   ”àªó@ùı{Â¨À_Ö €Òàªó@ùı{Â¨À_Ö Õ€ ´ı{¾©ı ‘ó ùó ª À ‘   ” r¡  Tó@ùı{Â¨À_ÖÀ_Öàª   ”ó@ùı{Â¨À_Ö Õ ÕÿƒÑ  c  ‘ı{©ı‘÷c©   d @ùä ù €Òà ¹Â ´ A8Õ4@¹@ùC¨6@Ü@“  Š € ±áƒš 0ŸÚ úà‡ŸšÀ ´õ[©@Ü@“A8Õûs	©  ŠÃ@ù #êA ŸšŸ"Õ€Òàc ‘   ”ü ªÀ µà@ù  ´à@ùÀ ´à@ùág@²  Ñ ë( Tà@¹  qÍ TóS©   ”ó ª  ´ €Rùk©   ”÷ ªàª   ”× ´   ãÂ ‘€R ‚Ò  @ù rã ù   ”ô ª` ´ ‚Òú@ù-  àª €Ráª   ”À6@¹C‹Â@ù€ ¨7À@ùáª` Ğ6aÜ@“a Š! «âƒ‚š!0ŸÚ? úá‡Ÿš ´`Ü@“A8Õ`  Š"@ù "êa ŸšŸ"Õâªàª   ”@ µá@ùã*âªàª‹$€R   ”ó *  q T|@“œ‹¿kL	 Tó@ùëé TsË@ñs’™šõ*¸ùÿ5á@ùã*âªàª‹ €R   ”ó *  qM
 T|@“" €Ráªàª   ”À6@¹A‹Â@ù ¨7Ä@ùàªÄĞ7  «âƒ‚š 0ŸÚ úà‡Ÿš  µ Õàª   ”à@ù   ” r` Tàª   ” €’óSE©õ[F©ùkH©ûsI©'   Ü@“   Š  «âƒ‚š 0ŸÚ úà‡Ÿš`ıÿ´"Ü@“" ŠÄ@ù_ $ê  ŸšŸ"Õâªáª   ” üÿµœ‹¿k-÷ÿT Õàª   ”à@ù   ” rA	 Tà@¹€  5à@ù ëA TóSE©  €Òõ[F©ùkH©ûsI©  ã@ù" @ùc ë €Ò! Tı{D©÷cG©ÿƒ‘À_Öà@¹ øÿ4àª   ”à@ù   ” r@ıÿTàª   ”çÿÿàªâª €R   ”³ÿÿ @ùàª rÀäÿT#ÿÿóSE©@ €’õ[F©ûsI©İÿÿõ[F©ûsI© €’Ùÿÿõ[F©ûsI© €’Õÿÿ €’óSE©õ[F©ùkH©ûsI©ÏÿÿàÂ ‘   ” rá  T`€’óSE©õ[F©ùkH©ûsI©Åÿÿàª   ”øÿÿàª   ”µÿÿa Ëó ª€‹ÑÿÿóS©õ[©ùk©ûs	©   ”óSE©ùkH©Óÿÿ Õ Õı{º©  !  ‘ı ‘ÿCÑ" @ùâ§ù €ÒÀ! ´õ»ùõ ªö¿ù A8Õ4@¹@ùb¨6 Ş@“  Š € ±áƒš 0ŸÚ úà‡Ÿšà ´¶Ş@“ó³ùô·ùÁŠ÷ÃùâªøÇùûÓùü×ù A8Õá ù @ù_  ê¡ŸšŸ"Õ€Òà£ ‘   ”ü ª  µ÷#	‘ €Ràª €Ò   ”á@ù ´àªâ€Ò   ”@ø·à#I9À 4àªá€R   ”  ñó€šà+@¹  qÍ T   ”ô ª` ´ €RùËùúÏù   ”ù ªàª   ”9 ´àª   ”!Ã ‘á ùø ªà ´ €‘à ù   ”@ù– ´û#‘ €R  Ö
@ùV ´ÀR@ù ÿÿ´ @ù@ùó  ´`@9   4áªàª   ”   4àªáª   ” şÿ5ÁN@ùÀ@ù¡  ´!ÌtÓ ëCıÿT  ËÔ 4… ! €Ò Õb‹B€_ø_  ë üÿTâ*! ‘? ë!ÿÿTŸş q@TzAûÿT`Û4ø” Ö
@ùûÿµà@ù   ”àª   ”à@ù   ” r! Tô 4† Qã#‘Ÿ q@ T`‹á*@ù Õ$ bØaø_ ëÉ  T! QbØ$ø? 1!ÿÿT €Rœ ‘eØ$øß ëşÿTáƒÀyø7? kÊ Tä#‘A8ÕC4@¹Øaøá ùå@ùA@ùàª¨6 € ±áƒš 0ŸÚ úà‡Ÿš` µó³Aùô·Aù÷ÃAùøÇAùùËAùúÏAùûÓAùü×Aù €’õ»Aùö¿Aù  ã§Aù" @ùc ë €Ò¡ TÿC‘ı{Æ¨À_Ö @ùàª_ r èÿTBÿÿ@ @ù r •š € ±áƒš 0ŸÚ úà‡Ÿšàûÿ´ A8Õâ@ù@ù_ !ê ŸšŸ"Õ€Òá£ ‘   ” úÿµó³Aùô·Aùõ»Aùö¿Aù÷ÃAùøÇAùùËAùúÏAùûÓAùü×AùÕÿÿàª   ”ÿÿàª   ” r TùËAùúÏAù@ €’ó³Aùô·Aùõ»Aùö¿Aù÷ÃAùøÇAùûÓAùü×AùÂÿÿ €R}ÿÿà@ù   ”àª   ” Ã ‘   ” r`  Tàª   ”  €’Õÿÿó³Aùô·Aùõ»Aùö¿Aù÷ÃAùøÇAùûÓAùü×Aù €’ªÿÿó³Aùô·Aù÷ÃAùøÇAùûÓAùü×Aù ÿÿàª   ”@ €’Àÿÿó³ùô·ùõ»ùö¿ù÷ÃùøÇùùËùúÏùûÓùü×ù   ” Õ Õı{¿© €Ò! €Rı ‘ A8Õ   ” |@“ı{Á¨À_Ö Õ Õ Õ" @ù¢ ´ 0@¹DÌE¹Ÿ  k  T  e @¹¿  q­ Tc  ‘  €Rc  ‘  ¿  kà  T|@“  bxb¸Ÿ kAÿÿT?  ù  €RÀ_Öı{º© A8Õı ‘óS©  a@¹  4CùŸ ë   T  €RóSA©ı{Æ¨À_Öõ[©  Ö ‘àª÷c©   ”d@¹÷ ª…ÎE¹Ÿ  qÍ Tx ‘ €Ò# ‘  Ÿ k TÃxb¸õ*B ‘¿ kAÿÿTùk©  9 ‘ûs©›"‘  <kBùàªB ‘áª   ” rÀ  TZ ‘šfùœjù›ÿŸÈ;kù`@¹# ‘  Q` ¹ Û`¸ Û5¸ùkD©ûsE©áªàª   ”  €RóSA©õ[B©÷cC©ı{Æ¨À_Ö Õı{»©   ı ‘÷c©  ‘øªá"D9? r` T  @¹  4ãA¹{@ù  q­ TäB‘å‚‘  €Òx`ø_ ëƒ  T¡x`ø_ ë T  ‘  kÿÿT  €R÷cC©ı{Å¨À_ÖóS©  ” ‘õ[©ö" ‘ùk© k@©ù *  qí T Õõ@¹¿ q T €R`~@“áªs Àz`¸_ë   T   ”áª€  ´   ” kà T¿kaşÿT @ù? k  T9@“ ù  €RóSA©õ[B©÷cC©ùkD©ı{Å¨À_Ö9 ? qüÿT @ù °R? k!şÿTóSA©õ[B©ùkD©Éÿÿ Õ  b  ‘ç ª@ÀD9 r€ Tc @¹  €RC 4E4A¹#x@ù¿  qÍ TFà‘D ‘ €ÒÂxaø ëƒ  T‚xaø ëÃ  T! ‘¿ kÿÿT  €RÀ_Ö A8ÕÌE¹  €Rá0 ¹À_Öı{»©A8Õı ‘óS©÷c©  ô ‘õ[©€bE93ÌE¹ 	 4  µ ‘àª8Cù   ”å@¹ö ª¿  q T¤ Q€2 ‘‚" ‘H$‹  _ ëà TC @¹B ‘kaÿÿTáªàª €Ò   ”àªóSA©õ[B©÷cC©ı{Å¨À_Ö¿ q` Tù# ù #‘‘!g@ù ë` T   ” r€  T!ƒL©  ù  ùå@¹ @€Ò Õûò k ù”" ‘¢ àªáªâ ¹ €Ò“Ú%¸   ”   ” rà Tù#@ùàªóSA©õ[B©÷cC©ı{Å¨À_Öàªáªu€’   ”öÿÿÕ€’ôÿÿá*      ‘   ”ù#@ùîÿÿ Õ Õı{¹©A8Õı ‘óS©õ[©  µ ‘÷c©  àª3ÌE¹   ”ä@¹ø ªŸ  qÍ Tö ‘ €ÒÅ" ‘  Ÿ k T£xb¸ô*B ‘kAÿÿTùk©   A8Õûs©9 ‘  Cùb ‘<kBùC#‘àªã7 ùáª   ” rã7@ùÀ  T{ ‘[gù\kùƒÿŸÈ#kùâ@¹Ö" ‘áªàªB Qâ ¹ÂÚb¸ÂÚ4¸   ”   ” r@ TùkD©ûsE©  €ÒóSA©õ[B©÷cC©ı{Ç¨À_Öáªàª   ”  €ÒóSA©õ[B©÷cC©ı{Ç¨À_Öá*      ‘   ”ùkD©ûsE©ëÿÿÿƒÑ      ‘ı{©ıƒ ‘óS©õ[©  µ ‘÷c© @ùá ù €Òàª   ”! €R  5  s ‘     x‘   ‘÷ ‘V €Rab9   ”ÿÿ ©ô ªÀ ´âC ‘á# ‘   ”@ 4á@ù ´`6A¹! ‹ b6¹ Ï ‹€ø€øàªß q`  T6 €Rëÿÿ`6A¹  4 "‘   ”ô *  5vÂ9vf9     ” rÀ
 T        ‘÷ ‘V €R   ”ÿÿ ©ô ªÀ ´âC ‘á# ‘   ”@ 4á@ù ´`A¹! ‹ b¹`Î ‹ˆ ù ùàªß q`  T6 €Rëÿÿ`A¹  4 ‘   ”ô *@ 5v"9vj9     ” r` T   â@ù @ùB ë €ÒÁ T  €Rı{B©óSC©õ[D©÷cE©ÿƒ‘À_Öó *   ” r€ T €Rœÿÿ   ” røÿTá*      ‘   ”¿ÿÿ   ” raüÿTá*      ‘   ”Şÿÿ   ”á*      ‘   ” €R…ÿÿ      ‘   ”Óÿÿ      ‘   ”¨ÿÿ Õ Õı{¹©ı ‘ûs©  óS©t ‘ùk©    ‘à7 ù   ”a@¹à3 ù?  qí Tt ‘õ[©    µ ‘Ö ‘÷c©  —" ‘ ‘ €Òàzs¸áª   ” €R  ´   ”âªÀ ´Cùš#‘àª\ ´kBùœ‘áª   ” r€  T–ç©:ÿŸÈkù€@¹s ‘ kıÿTõ[B©÷cC© ¹áF©   ”€bE9à 5€jE9Ÿ"9Ÿb9@ 5€fE9ŸÂ9Ÿj9À 5Ÿf9óSA©ùkD©ûsE©ı{Ç¨À_Ö      ‘   ”Ÿ"9€jE9Ÿb9 şÿ4      ‘  ‘   ”€fE9ŸÂ9Ÿj9€ıÿ4      ‘  ‘   ”Ÿf9óSA©ùkD©ûsE©ı{Ç¨À_Ö Õ Õ Õá * xWÓ€ 4#|Süq@ T!X }€R! 	2XQ!|¤›_  qm Tà{@²! Âš_P qŒ  Tà{@²?  ë Ğ€š  q €ZÀ_Ö@ÿÿTÂ€RB  K  €Ò_  qÿÿT!(Âšóÿÿ  q HˆRà r €ZÀ_Öı{¼©   ı ‘óS©  ‘  @9 r¡  T  €RóSA©ı{Ä¨À_Öõ[©u" ‘ôªàª÷c©   ”v2@9á ªx^C)àªu"@¹   ”Ö  4€@ù€  ´a@ù?  ëà  T  €RóSA©õ[B©÷cC©ı{Ä¨À_Öà*·ÿÿ—å *à*´ÿÿ—æ *à*±ÿÿ—Š@©? q`  T? qÁıÿTB 4_ q  T_ q!ıÿTà *€ ùõ[B©÷cC©Îÿÿá* ùõ[B©÷cC©Éÿÿá* ùõ[B©÷cC©Äÿÿ ñ 
 Tı{¼©ı ‘óS©ô ª  @Ñõ[©öª ù? r  T ù? r  T8ùa  7 4ù  6U @ùu ´àª  !  ‘÷ ù   ”  ñ“€Ràªó“  !  ‘   ”  ñ`> “  àª!  ‘   ”  ñ`*   “!  ‘àª   ”  ÷ ª!  ‘àª   ” ´s €  ´s* Q qm TÀ
@¹ k
 TÀ@ù`  ´  ‘   ”àª   ”  ÑÀ ùÓ
 ¹÷@ù  €RóSA©õ[B©ı{Ä¨À_Ö  €RóSA©õ[B©÷@ùı{Ä¨À_Ö  €RÀ_Ö`üÿµãÿÿ Õı{¾©      ‘ı ‘óS©   ‘?|©?  ¹   ”! €RÀ  5 9  €RóSA©ı{Â¨À_Öó *   ” rà  T €R 9  €RóSA©ı{Â¨À_Öá*      ‘   ” €Röÿÿı{¾©   ı ‘ó ù  ‘ @92 9  9! 5`@ù€  ´  ‘ ù   ”ó@ùı{Â¨À_Ö      ‘   ”õÿÿ Õ ÕÿCÑ  !  ‘ı{©ıÃ ‘" @ùâ ù €Òÿ ùÿ ¹  ´A8Õ#4@¹"@ùÃ¨6Ü@“!  Š!P ±âƒ‚š!0ŸÚ? úá‡ŸšA	 ´óS©Ü@“A8ÕB  Š#@ù_ #ê ŸšŸ"Õ‚€ÒàS ‘   ”€ µ     ‘  @9 r  Tà@¹` 4`@ùÀ ´t" ‘àª   ”á ‘â'@¹# €Rc2 9b" ¹$A©á ªàªd©   ”óSD©  €Ò  ã@ù" @ùc ë €ÒA Tı{C©ÿC‘À_Ö# @ùá ª r@ùÿTÇÿÿâ ‘     c  ‘   ‘ €Ò   ”à@ùÀ ´` ùÙÿÿt" ‘àª   ”á ªàª2 9   ”  €ÒóSD©ŞÿÿóSD© Õ €’Úÿÿ €’ØÿÿÀ€’óSD©Õÿÿ@€’óSD©ÒÿÿóS©   ”ÿCÑ  !  ‘ı{©ıÃ ‘" @ùâ ù €Ò€ ´A8Õ#4@¹"@ùã¨6Ü@“!  Š!€ ±âƒ‚š!0ŸÚ? úá‡ŸšÁ ´ó# ùÜ@“A8ÕB  Š#@ù_ #ê ŸšŸ"Õ€Òà# ‘   ”  µ  s ‘àª   ”á#@9åA©?  qã#@¹æŸá ªàªf" 9e©c" ¹   ”ó#@ù  €Ò  ã@ù" @ùc ë €Òá Tı{C©ÿC‘À_Ö# @ùá ª r úÿTÎÿÿó#@ù Õ €’ïÿÿ €’íÿÿó# ù   ”À ´ı{½©ı ‘óS©  s ‘ô ªàªõ ùõª   ”á ªc"@9c 4`
@ù  ñUúá  T`@¹€ ¹`@¹€
 ¹`"@¹€ ¹àª   ”óSA©õ@ùı{Ã¨À_ÖÀ_Ö Õ     @9À_Ö Õ    @9? r`  T  €RÀ_Öı{»©ı ‘óS©  ‘õ[©  @9÷c©  Á  5! €Râ@¹ 9Á@¹‚† )! €R  9  s ‘s	 ´  µ ‘àª   ”€2@9 r  Tàª   ”   ”€6@9 rÁ T`2B9€6uvAùù# ùõ  ´ @ù@  ´   ”àª   ”vùxrAù  x ´  ‘áª   ” +@¹` 4 €R Õ ~zÓµ   ‹ @ù   ” +@¹¿ k#ÿÿTàª   ”rù   R€Ò r  @ù   ”õ ª      ‘   ”â ª¿ ñ@ú` Tàª €@ ?Öuj ù`^@ù   ”^ ù`v@ù   ”v ù  ‘   ”ù#@ù  €R€6 9        ‚’  ‘á!ª_!ø     „’   ‘á!ª!ø    €Rà ¹@ €R?  9 €RÀ ¹ €R €Ò  €R   ”  €RóSA©õ[B©÷cC©ı{Å¨À_Ö     ‘R  æÿÿ   ‘U  éÿÿ      ‘   ” r€  Ta‚@©  ù  ù @€Ò! €R Õûò2 9`
 ù‹ÿÿàª   ”Àÿÿ Õ Õ    @9? r  Tı{¼©ı ‘  9óS©    ‘” ‘”  ´`2@9 r T`@9  4  b@¹    9"  ¹a
@¹  ¹  €RóSA©ı{Ä¨À_Ö  €RÀ_Öõ[©  µ ‘  Ö ‘àª÷c©   ”¸@ù  âªà ‘áª   ” r   T÷ ‘•â ©ÿŸÈ· ùàª   ”`@92 9õ[B©÷cC© ûÿ5ßÿÿq €ùa|_È!øs’a|È¢ÿÿ5ªÿÿ €ù|_È!ør’|È¢ÿÿ5§ÿÿı{¾©    ı ‘óS©  „  ‘c  ‘ €R €R  €R   ”` ¹@ø6   ” r¡  Ta@¹      ‘   ”t@¹     ” €R   ”   ” r¡  Ta@¹      ‘   ”à*óSA©ı{Â¨À_Öı{¼©! €R‚©ƒÒı ‘õ[©    óS©   @¹÷ ùw ‘Ô@ùá 9”‹`ø7   €Rc  ‘ €R   ”  Á@ù? ë¥  T   ”á@¹€€RAÿÿ5`@¹  4   ” r¡  Ta@¹      ‘   ”   ”  s ‘àª   ” €R  €R   ”   ”   ”àª   ”  €  ¹   ” r  T      ‘   ”óSA©õ[B©÷@ùı{Ä¨À_Ö                                                                                                                                                                                ÿÿÿÿ                                                                                                                                                                                                                                                                                                                                                                                    @                                                                                                                                                                                                                                                                                                                                      qx                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                              qx      3qx: register_chrdev failed: %d
       6qx: ready (major %d, commands 0x800..0x812)
  4qx: %d ioctl still active, unloading anyway
  6qx: unloaded
 6nb9: hidden pid %d
   6nb9: recovered pid %d
        proc_pid_lookup next_tgid       4nb9: do_exit kprobe unavailable: %d
  proc_task_lookup        4nb9: /proc pid lookup guard unavailable: %d
  4nb9: proc lookup symbols missing, direct /proc scan guard disabled
   proc_pid_readdir        4nb9: /proc readdir guard unavailable: %d
     4nb9: proc readdir symbols missing, /proc listing guard disabled
      do_exit find_task_by_pid_ns     find_ge_pid     gyro    accel   gsensor sensor  magn    4nb9: input_event kprobe unavailable: %d
      input_event     module_remove_modinfo_attrs     version=1.0.0 description=QX 0x800..0x812 char-device ABI for Linux 4.19 arm64 author=mahdi bin iqbal <islamdmahadi943@gmail.com> license=Dual MIT/GPL  srcversion=9179775D758AF014C697999      depends= name=qx vermagic=4.19.325-cip136-st20 SMP preempt mod_unload modversions aarch64              zR x ¼             ACF˜—N”	“
B–•Aš™Cœ›_ÔÓAÖÕAÚÙAÜÛBØ×HİŞ A—˜E“
”	•–™š›œT
ÔÓAÖÕAØ×AÚÙAÜÛAIÔÓAÖÕAØ×AÚÙAÜÛB“
”	•–—˜™š›œFÓÔÕÖ×ØÙÚÛÜA”	“
A–•A˜—Aš™Aœ› <   Ø       L   A@B“”C•–—g
Şİ×ÕÖÓÔ Av
Şİ×ÕÖÓÔ A            ”    A D“”_ŞİÓÔ ,   <      ü    A@D•–C“”C—sŞİ×ÕÖÓÔ         zR x p             BP
	B•–D˜—C”“H™aÙDÔÓAØ×BŞİÕÖ AP“”•–—˜™
	CÙB ÓÔÕÖ×ØİŞAP“”•–—˜™
	   (   Œ       ø    A CB“”v
İŞÓÔ A   ,   ¸       d   ABB“”C•O
İŞÕÓÔ A     è       p          ü       ì   A`D“
”	E–•EÖÕCŞİÓÔ A`“
”	•–A˜—Cš™Bœ›H
ÖÕAØ×AÚÙAÜÛAŞİÓÔ Aw
ÖÕAØ×AÚÙAÜÛAŞİÓÔ AM
ÖÕAØ×AÚÙAÜÛADÖÕAØ×AÚÙAÜÛ   ,         ¼    B B“”a
ŞİÓÔ AGŞİÓÔ   (   À      T    B B“F
ŞİÓ AGŞİÓ       ì      <    B B“HŞİÓ    T         <   A`B“
”	B™šB•–C›I˜—nØ×GŞİÛÙÚÕÖÓÔ A`“
”	•–—˜™š›    h      $    ECŞİ    Ä   ˆ      L   ApB•
–	C—˜J”“Uš™Aœ›DÚÙAÜÛFÔÓA“”™š›œZ
ÔÓCÚÙAÜÛAŞİ×ØÕÖ AKÔÓBÚÙAÜÛCŞİ×ØÕÖ Ap“”•
–	—˜™š›œX
ÔÓCÚÙAÜÛAŞİ×ØÕÖ AEÓÔÙÚÛÜB“”™š›œD
ÔÓAÚÙAÜÛAAÚÙAÜÛ   D   P      à   ACF“}ÓIİŞ A“R
ÓAI
ÓAAÓB“A
ÓACÓA“ T   ˜          ACF”“AÔÓIİŞ A“”R
ÔÓAE
ÔÓAJ
ÔÓAAÔÓB“”AÔÓB”“  @   ğ      \   ACF”“uÔÓHİŞ A“”B
ÔÓAGÔÓD”“   D   4      ¤   A`CF“”P–•dÖÕB•–JÖÕJ
İŞÓÔ AE•–KÖÕC–•          zR x (          \    A B“N
ŞİÓ ADŞİÓ   ,   D       H    B B“GŞİÓ B “DŞİÓ ø   t       x   A CB—˜T–•Cœ›W”	“
Eš™m
ÔÓAÖÕAÚÙAÜÛAbÔÓBÖÕAÚÙAÜÛIİŞ×Ø A “
”	•–—˜™š›œPÓÔÕÖÙÚÛÜE“
”	•–›œAÔÓB
ÖÕAÜÛAAÖÕAÜÛB•–›œAÖÕAÜÛB“
”	•–™š›œB
ÔÓAÖÕAÚÙAÜÛAF
ÔÓAÖÕAÚÙAÜÛAJÓÔÕÖÙÚÛÜA”	“
A–•Aš™Aœ›BÔÓAÚÙ   p      ¸   A`D°E•B–N“
A”	B—B˜A›Aœe™AšpÓAÔA×AØAÙAÚAÛAÜBÕAÖG`AŞİ A°•–E“
”	—˜™š›œT
ÓAÔAÕAÖA×AØAÙAÚAÛAÜAHÙAÚBÓAÔAÕAÖA×AØAÛAÜA“
”	•–—˜™š›œNÙÚAÓAÔAÕAÖA×AØAÛAÜB“
”	•–—˜›œAÓAÔA×AØAÛAÜA“
”	—˜™š›œDÓÔÕÖ×ØÙÚÛÜA“
A”	A•A–A—A˜A™AšA›Aœ           $    AGŞİ           zR x           `       L   ,          A`C“
”	I
ŞİÓÔ AA–•D˜—Rš™Cœ›UÚÙAÜÛFÖÕAØ×AŞİÓÔ   P   |       L   AP
	C—˜Z
Şİ×Ø AA”“C–•Bš™^
ÔÓAÖÕBÚÙAŞİ×Ø AHÔÓAÖÕAÚÙ     Ğ       €       H   ä       h   AP
	D“”—˜E•–^
Şİ×ØÕÖÓÔ AC™[ÙE
Şİ×ØÕÖÓÔ AG™EÙl   0      T   ApD“”•
–	C—˜Tš™Cœ›_ÚÙAÜÛE
Şİ×ØÕÖÓÔ AHŞİ×ØÕÖÓÔ Ap“”•
–	—˜™š›œEÚÙAÜÛ4          T   A`CC“”•–C—˜e
İŞ×ØÕÖÓÔ A  L   Ø      „   ApB›œB“”B™šJ–	•
E˜—^ÖÕAØ×R
ŞİÛÜÙÚÓÔ AXŞİÛÜÙÚÓÔ        zR x                  X   ,          A@C“”G
ŞİÓÔ AA–•D˜—P
ÖÕAØ×AŞİÓÔ AU
ÖÕAØ×AC
ÖÕAØ×ACÖÕAØ×   \   ˆ       X   C@B“”C•–Q—n×DŞİÕÖÓÔ A@“”•–—D×AŞİÕÖÓÔ C@“”•–—   0   è       „    A D“”K
ŞİÓÔ AI
ŞİÓÔ A             T    A C“L
ŞİÓ AH   @      °   APCT”“bÔÓI
İŞ AE“”T
ÔÓAAÔÓE“”B
ÔÓABÔÓB”“         zR x ,              APCR“[ÓI
İŞ AE“AÓF“  $   H       |    B0B“”E•TŞİÕÓÔ        zR x                  <   ,       h   GP
	B“”B•–C—˜]™wÙ_
Şİ×ØÕÖÓÔ AU™   <   l       è    E@C“”SŞİÓÔ C@“”A–•F˜—RÖÕAØ×     ç	T»    module_layout                                           ÀûÃk    __unregister_chrdev                                     —YKˆ    kobject_put                                             ê‰,    kmalloc_caches                                          åœ°Ò    __kmalloc                                               ù‚¤ù    msleep                                                  c.Ò    put_pid                                                 ä_ş³    up_read                                                 Óé^â    _raw_write_lock_irqsave                                 x_á+    perf_event_disable                                       `B    unregister_kprobe                                       $o3    register_kretprobe                                      Ã(    pid_nr_ns                                                    register_kprobe                                         á}P¯    __arch_copy_from_user                                   e“?´    ktime_get                                               évöÃ    __register_chrdev                                       2:	¦    mutex_unlock                                            Ê1W    mmput                                                   ™Ÿöv    kobject_del                                             99dH    perf_event_enable                                       å‹B$    strncpy_from_user                                       Ôáfà    sysfs_remove_group                                      ¦Pº    jiffies                                                 W+z:    down_read                                               Z%Õâ    strcmp                                                  Ÿ    _raw_write_unlock_irqrestore                            ­d·Ü    memset                                                  
8    _raw_spin_unlock_irqrestore                             …Å    printk                                                  UrSá    __list_del_entry_valid                                  ±!=y    get_task_mm                                             èµ€ô    unregister_kretprobe                                    ‘DfÅ    _raw_spin_unlock_irq                                    çÖ®A    mutex_lock                                              ¨&m    strstr                                                  Ù¶ù    unregister_hw_breakpoint                                ñÛ,    synchronize_sched                                       ¯t+¶    refcount_dec_and_test_checked                           ×Í9D    pid_task                                                y‘`    synchronize_rcu                                         ½óh    __list_add_valid                                        E™|    __task_pid_nr_ns                                        À;ª`    class_for_each_device                                   ;›    init_task                                               E˜Ÿ    strrchr                                                 ]öÖ    access_process_vm                                       OÃ]ô    input_class                                             O¹N0    put_device                                              ²A)k    __arch_copy_to_user                                     )ÍŞ    __stack_chk_fail                                        å¨¢    kmalloc_order_trace                                     ”G    _raw_spin_lock_irq                                      ux-^    cpu_hwcap_keys                                          ““üè    kmem_cache_alloc_trace                                  	vQ    _raw_spin_lock_irqsave                                  x {¿    get_device                                              )ÅÒ    init_pid_ns                                             šÀuø    find_get_pid                                            ºz    kfree                                                   ~¤)H    memcpy                                                  *Pç    module_mutex                                            DÕ    __put_task_struct                                       'ªÕs    get_pid_task                                            ï—zÆ    register_user_hw_breakpoint                             ‹g    __stack_chk_guard                                       5–¸    arm64_const_caps_ready                                  ÎG+O    find_pid_ns                                             HŸÛˆ    __check_object_size                                      GCC: (Ubuntu 11.4.0-1ubuntu1~22.04.3) 11.4.0  GCC: (Ubuntu 11.4.0-1ubuntu1~22.04.3) 11.4.0  GCC: (Ubuntu 11.4.0-1ubuntu1~22.04.3) 11.4.0  GCC: (Ubuntu 11.4.0-1ubuntu1~22.04.3) 11.4.0  GCC: (Ubuntu 11.4.0-1ubuntu1~22.04.3) 11.4.0  GCC: (Ubuntu 11.4.0-1ubuntu1~22.04.3) 11.4.0  GCC: (Ubuntu 11.4.0-1ubuntu1~22.04.3) 11.4.0  GCC: (Ubuntu 11.4.0-1ubuntu1~22.04.3) 11.4.0                                                                                                                                            	                                                                                                                                                                                                                                                                                                                   ñÿ                
                      
      ˜                    ˜       #       &     À       	       7     É              J     Ñ       I       
                      a                    
                      i             @      v    ñÿ                €                      ƒ           L      
     	                 
                      €                      Œ             ”       €                      ”             ü       
                      œ                    
                      ¤                    
                      ­                    ·                   À                    ×            A       ò     O       3           ‚              
                        ñÿ                €      °              (    Ä      ø       =    À      d      
                     V                  ^                   
                     
      |              l   ñÿ                €      p              
      ô              v   ñÿ                €      #                  #      `       “    ğ#                 %      L      °    `&      €       
                      
      X               Ä    X       ˆ       Ğ    à       ¸       Ü    ˜      ˆ       
                     ë                  ñ                  ú                 	                                       0             )    @             :    D             F    H             U    X             c    h             r    i                 j             
                     “   ñÿ                €      -                  -             ®     .            
      p              »    4/      X      
                     É           ˆ       
      p              Õ    p             ä    x             ò    |             ş    €                 ˜             
      Ä
                 ñÿ                €       3              
                     '                  
      L              9   ñÿ                €      À4              
      Ø              
     	 p               
      È              G    È             V    É             `    Ì             y    Ğ             ‘    Ô                 Õ             
      ¸              ±    ”
      ì      ¿    ”      <       Î                     â    @      T       ğ                     ü                         1      T       !    Ğ      <      .            À      <                     N    `      \      a                     }                     Š    Ğ      H       —                     ©    0      „       ·                     Ä            ü       Ó                     Ú                     à    @4      |       ó                                                                                     .                     E    $
      p       Q            ”       ]    à&      h      j    °            z    €      ¼       ‰                     ˜    ¤)      T      ¦    8               ´                     Ç                     Û                     ì    À      ¤      ü                                                               '                     /                     A                     I                     S    p      \       `           x      m                     ƒ                     ”                     ¥                     µ                     Ê                                       Ö                     ô                                                               &    €      à      5                     @                     U                     j                     †    P(      T      –    ¨              £    `#      $       ²                     ¾                     Õ                     Ü                     ê                                                     ¸                           $                     9                     F                     c                     m                     t                     |                                          ¡                     ³                     ¿                     Å     ,      „      Ó                     à          $       ò    @7      è       	                     	                     "	    p1      °      j                     /	                     E	    4      L      n	                     Š                     W                     U	    À4             l	                     ~	                     ‘	    Ğ4      h      ¤	                     ¼	                     Ä	                     Ì	    `             Ş	                     ƒ                     å	                     ï	                     ş	                  

                     
                     *
     3              qx.mod.c $d __UNIQUE_ID_srcversion53 __module_depends __UNIQUE_ID_name52 __UNIQUE_ID_vermagic51 _note_6 ____versions qx_main.c $x qx_ioctl qx_init qx_exit qx_fops qx_major qx_active qx_dying __UNIQUE_ID_version108 __UNIQUE_ID_description107 __UNIQUE_ID_author106 __UNIQUE_ID_license105 nb9_bp.c nb9_bp_enable.part.0 nb9_bp_apply_info.part.0 nb9_bps nb9_bps_mutex nb9_mem.c nb9_proc.c nb9_pid_guard_ret nb9_exit_pre nb9_readdir_pre nb9_pid_guard_entry nb9_exit_kp nb9_pid_krp nb9_readdir_kp hid_n hid_pids nb9_readdir_ok nb9_rd_n nb9_rd_addr nb9_rd_end nb9_pid_guard_ok nb9_guard_n nb9_guard_addr nb9_guard_end nb9_exit_kp_ok nb9_pid_krp_ok nb9_readdir_kp_ok nb9_gyro.c nb9_float_milli nb9_gyro_pre nb9_pick_gyro nb9_gyro_kp nb9_gyro_kp_ok nb9_gyro_lock nb9_gyro_on nb9_gyro_cfg nb9_gyro_dev nb9_tracking.c nb9_tracking_lock nb9_stealth.c nb9_stealth_on nb9_saved nb9_saved_dmesg_restrict nb9_saved_kptr_restrict nb9_unlinked nb9_sysfs_detached nb9_bp_create nb9_bp_disable __check_object_size nb9_bp_enable find_pid_ns arm64_const_caps_ready nb9_gyro_exit nb9_bp_clear __this_module __stack_chk_guard nb9_cmd_bp_disable register_user_hw_breakpoint get_pid_task nb9_task_put __put_task_struct nb9_gyro_init module_mutex cleanup_module memcpy kfree nb9_tracking_apply find_get_pid init_pid_ns get_device _raw_spin_lock_irqsave kmem_cache_alloc_trace nb9_bp_find init_module nb9_cmd_hide nb9_bp_overflow nb9_bp_destroy cpu_hwcap_keys nb9_proc_init nb9_cmd_mutex _raw_spin_lock_irq kmalloc_order_trace __stack_chk_fail nb9_cmd_bp_hits __arch_copy_to_user put_device input_class modules access_process_vm strrchr init_task nb9_task_get nb9_cmd_copy class_for_each_device __task_pid_nr_ns __list_add_valid synchronize_rcu kallsyms_lookup_name nb9_hook_bp refcount_dec_and_test_checked synchronize_sched unregister_hw_breakpoint strstr nb9_cmd_bp_add mutex_lock _raw_spin_unlock_irq unregister_kretprobe kallsyms_lookup_size_offset nb9_cmd_recover nb9_tracking nb9_cmd_getpid get_task_mm __list_del_entry_valid printk tasklist_lock _raw_spin_unlock_irqrestore do_syslog nb9_cmd_base memset last_unloaded_module tainted_mask _raw_write_unlock_irqrestore down_read strcmp jiffies sysfs_remove_group strncpy_from_user perf_event_enable kobject_del mmput nb9_proc_exit mutex_unlock nb9_bp_apply_info nb9_stealth_disable __register_chrdev ktime_get nb9_cmd_gyro __arch_copy_from_user nb9_bp_get_hits nb9_stealth_is_enabled unregister_kprobe perf_event_disable nb9_stealth_enable _raw_write_lock_irqsave up_read put_pid nb9_cmd_bp_enable msleep __kmalloc kmalloc_caches qx_cmd_base __unregister_chrdev kobject_put nb9_tracking_set               ƒ                    ƒ           ˜         ×           ¼         Ã           Ì         Ë           ä         ¥           ô         §                    ¼                   Ç           L        È           \        È           ¤        á           ¬        Î           ´        ‡                   ƒ                   ƒ           „                    ¨        á           °        Î           ¸        ‡           ì        ‡                              4                   <                   P        ›           T        ›           \        µ           Œ        ë           ˜        Ğ           Ü        ¹           è                   ì                           ¨           <        ã           X        Ğ           t        ´           „                   °        ¨           À        Õ           Ø                   è        „           ü        Ÿ                   è                   –           @                   à        ’           P        Ô           ¸        Œ           x                   ˆ        À           È        ƒ           Ì        ƒ                   Ã           X        —           `        —           p        …           €        Ì                   ƒ           ˜        ƒ           ¸                   Ø        ƒ           à        ƒ           ü        Ã           È	        Œ           Ğ	        ’           ä	        Œ           ğ	        À           ô	        ƒ           ü	        ƒ            
                   $
                  (
                  4
                  4        §           P                   `                  h                  Œ        µ                             ä        Ğ           ì        ‡           ø                   ,        «           H        Ğ           h        ‡                             ”                           µ           ¨        ½           Ğ        Ş           Ø        ²           ä        ‡           ì                  ğ                           Ğ                                                         Ğ           (                   p        Ì           °        Ş           Ü                  ä                           µ                             ,                  `        ½           €        Ğ           Œ        Ş           ”        ²           œ        ‡                              °                   ¸        µ           Ø        Ğ           ø                  ü                           µ           t                  x                  €        µ           „                  ì        Ğ                   œ           L        æ           Ü        Œ           ğ        ¶           ü        Ğ                   |           L                   ˆ        æ           ˜        ¶                    Ğ                               @        ¶           H        Ğ           \                   „        ƒ           ˆ        ƒ                    ×           8                  <                  @                           ƒ           ¨        ƒ           ğ        z                                                                 \                   d        ƒ           h        ƒ           à        ×                                                                         ƒ           ˜        ƒ           à        z                    Ì                                                                  \                   d        ƒ           h        ƒ           à        ×           è                  ì                  ô                  L        Ş           \        ƒ           d        ƒ           ¸                   Ä        ƒ           È        ƒ           L        ×           x        Ø           Ü                    è        ƒ           ğ        ƒ           `                   „                   ”        †           ¤        â           è        °                   ˆ           $        ƒ           (        ƒ           °        ×           ğ                           †                   â                   ç   `       (        ç   `       4        “           X        |           ¼        ×           Ü        ¤           4        ¤           T        |           ”                   œ        °           ¬        ˆ                               $                   ,        °           `        ƒ           h        ƒ           ”                   œ        °           ¬        ˆ           À        Ã           ,        °           T        ˆ           `        ˆ           ˆ                   ¤        ƒ           ¨        ƒ           D        ×           `        Ã           t        Ë           Œ        ¥           ¤                   ¼        †           È        â           Ô        ¼           ğ        Ç           4         È           D         È           ¸         á           À         Î           È         °           ¤!        ƒ           ¬!        ƒ            "                    X"        ˆ           d"        °           ¬"        á           ´"        Î           ¼"        °           Ì"        ˆ            #        ˆ           T#                   t#        ª           ¨#                  ¬#                  ¸#                   $                  $                  ,$        ¿           0$        ¿           <$        à           @$                  T$                  „$        ¦           ˆ$        ¦           ”$        ¦   È       $        ¦   È      ¨$        «           ´$        ¦   È      È$                  Ô$                  ğ$        Æ           %                   %                  4%                  %                   ”%                   à%        ~           ì%        Ú           `&                  d&                  x&                  ô&                  ø&                  '        ¿           '        ¿           '        à            '                  h'        Æ           ¤'        ½           ¼'                  Ü'                  è'        Æ           ì'        Ü            (        Æ           4(                   8(                   <(        ¾           d(        ¿           h(        ¿           p(                  |(        à           €(                  (                  À(        ¦           Ì(        ¦           Ğ(        ¦   È      Ø(        ¦   È      ğ(        «            )        ¦   È      )                  ()                  4)        Æ           8)        Ü           l)        Æ           Œ)           ¸       )           ¸       ”)        ¾           ¨)        ƒ           ¬)        ƒ           À)           X       Ä)           X       Ü)        Ù           è)                  ì)                  ğ)           Ø       ô)                  ü)           Ø        *                  *        ­           $*        ¸           p*        Û           ˆ*        Ü           ”*           è       ˜*           °      œ*           è        *           °      ¨*        ­           À*        ¸           +        Ù           $+        Ü           0+        ƒ           8+        ƒ           h+        Ü           |+        Ü           Œ+           8      +           8      ”+        ¾           œ+        Ü           ¬+           È      °+           È      ´+        ¾           ¼+                   Ä+           ø       È+           ø       Ì+        ¾           Ø+           ø      Ü+           ø      à+        ¾           è+           h      ì+           h      ğ+        ¾           ,                  ,                  ,        ¿            ,        ¿           (,        à           ,,                  <,                  D,                   H,        ¦   È      L,                   P,        ¦   È      X,        ¦           `,        ¦           p,        ~           |,        ¯           ¤,        «           Ô,                  Ü,        Æ            -           X       $-           X       (-        İ           <-           X       @-           X       H-        İ           \-           X       `-           X       h-        ·           $.           p      0.           p      4.           p      d.        ’           |.        À           Œ/           p      /           p      ˜/        ³           ¬/           x      °/           x      ´/        ³           Ä/           €      Ì/           €      Ğ/        ³           Ü/           ˆ      ä/           ˆ      ì/        ³           ğ/                 ø/                  0        ³           40        ¡           <0        ‘           ”0                  ˜0                  ¤0           p      ¨0           p      ´0        Ù           À0           p      Ø0        Ü           è0           p       1           ˜      1           ˜      1        ¾           1           p      $1           p      (1           p      01           p      H1        ¡           X1                  \1                  `1        İ           t1        ƒ           x1        ƒ           ô1        ×           ü1           p       2           p      2           p      (2        ’           P2        À           \2        ƒ           d2        ƒ           ˜2           4/      œ2        ¢            2           4/      ¤2        ¢           ¬2        ©           È2        ’           Ø2        À           3                   $3        ƒ           (3        ƒ           œ3        ×           ¤3                  ¨3                  °3        ’           Ü3        À           è3        ƒ           ğ3        ƒ           <4                   P4                  T4                  h4        ’           ¤4        À           À4           È      Ä4           È      Ğ4           È      Ô4           È      ô4           È      ü4        å           5        Ö           5        Ö           5        å           (5           È      ,5        ‚           05        ‚           85        Š           <5        Š           D5        µ           X5        Ğ           \5        ¬           ˆ5        ê           5                   œ5        ‚   P       ¤5        ‚   P       ¬5        Ê           Ğ5                   ä5                   ì5        ç   8       ü5        ç   8        6        “           6           Ø      6           Ø      6        ­           86        ê           D6        ê           L6        ‚   P       P6        Í           h6        Å           p6        Å           ˆ6        Å           ”6        Ä           œ6        Ö           ¤6        Ä           ¬6        å           ¼6        Á           Ø6        Å           Ü6        Å           è6        Å           ô6        ‚          ø6        ‚          ü6        ½           07                   @7           È      D7           È      X7           È      `7        ‚           d7           È      h7        ‚           „7        Ö           Œ7        å           ”7        Ö           œ7        å           ¼7        £           À7        £           Ä7        Š           È7        Š           Ô7        µ           Ü7        ‚          ä7        ‚          ì7        «           ø7        ‚          8        Ğ                                                                                                               ,         Ó           0                    8         Ü           D                    H                   L                   P         ¾           T                    \         š           d         ‰           h         Ü           t                    x            0       |            0       €         ¾                    É                                                    $                    ,                    0         É           @                    H                    P         é           X         É           d         ä           t                    |         Ü           ˆ                    Œ            `                   `       ”         ¾           ˜         ±           œ         ›                     ›           ¨         µ           ´                    ¸         €           ¼         Ï           Ä         Ğ           Ì                    Ğ         Ü           Ü                   à                   ä         ¾                        ,                  è                                     0                  è               ™   Q                    œ      $            €      (                   0                   4            €      8         ™   Q       @            \      D            €      H                   P            $      T            @      X                   `            (      d            @      h         ™   Q       p            `6      t            Ø6      x                   €            d6      „            Ø6      ˆ         ™   Q                   |6      ”            è6      ˜                                €6      ¤            è6      ¨         ™   Q                                             (            (       0            (       H         ›          P         ›          ˆ            @      ˜            ğ#                 H      h           #      p           `&      È           `      Ø           %      P           È      `            .      p        •           x        ‹                     ‚           H                  P                                      Ü                                     @                   „           °      ø           Ä      $           À      T           $
      h           ”
      ü           €      ,           @      X           ”      |           Ğ      Ô                 ô           4      ¼           €                 `      \           `                  À      ü           p      (           Ğ      X                  T                  t           `#      ¨           #      ¼           ğ#      	           %      `	           `&      t	           à&      À	           P(      0
           ¤)      h
            ,      Ì
           -      à
            .      <           4/      œ           0      Ğ           1      ô           p1      T            3      „           @4      À           À4      Ô           Ğ4                 @7       .symtab .strtab .shstrtab .note.gnu.build-id .note.Linux .rela.text .rela.init.text .rela.exit.text .rela__jump_table .rela.data .rela.gnu.linkonce.this_module .init.plt .text.ftrace_trampoline .rela.rodata .rodata.str1.8 .modinfo .rela.eh_frame __versions .bss .note.GNU-stack .comment                                                                                      @       $                              .                     d                                     ?                     €       X8                             :      @                ‡      1                          J                     Ø8      ”                              E      @               (¸      à                          Z                     l9      ü                              U      @               º      Ğ                          j                     h:      °                              e      @               Ø¼               	                 |                     ;      ¨                             w      @               ğ¿      h                          ‡                     À=      À              @               ‚      @               XÁ      0                           ¦                     €A                                    ¡                     A                                    «                     ‚A                                    È                     ˆA                                    Ã      @               ˆÁ      H                           Ğ      2               ¨B      ô                            ß                      E                                   í                     ÀF      L                             è      @               ĞÁ                                ÷                     T      @                                                 Pe      Ö                                                  Pe                                          0               Pe      p                                                  Àf                z                 	                      à|      ;
                                                   ØÅ                                    ELF          ·    @     @       È          @ 8  @                   @       @     d      d                   è       è @     è @     $       $              Qåtd                                                           GNU Öº‰”I
Û?ËØy—ªÜ¨€Ò |@“ €Ò €Ò €Ò €Ò €Ò  Ô   ı{¾©á ªı ‘  @ù ql  T@ €Rğÿÿ—€Ò`€’B €Ò €Ò €Ò €Ò!@ù  Ôæ ª` ø¶  €Rôÿÿ ñ  T€Òa €Ò €Ò  Ô(€Òàª €Ò  Ô(€Ò  €Ò €Ò €Ò €Ò €Ò €Ò  Ô  €Ò  Ô@ €Ò  ÔÂÒàC ‘¨€Ò €Ò €Ò €Ò €Ò €Òæ©  Ô÷ÿÿà ‘Êÿÿ—   Ô       zR x       àşÿÿ$          ,   ğşÿÿÔ    A    D   ¬ÿÿÿ       GCC: (Ubuntu 11.4.0-1ubuntu1~22.04.3) 11.4.0  .shstrtab .note.gnu.build-id .text .eh_frame .comment                                                                              è @     è       $                                           @                                        $             @           T                              .      0               d      -                                                   ‘      7                              