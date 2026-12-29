# The bootloader loads the kernel from the UBI volume with ID 0, which is a
# static volume on the stock firmware.
sr1041y_do_upgrade() {
	local ubidev vol

	CI_UBIPART="KernelB"
	CI_KERNPART="ubi_kernel"

	# Make room on the first install, when bank B still has the stock firmware
	ubidev="$(nand_find_ubi "$CI_UBIPART")"
	[ -n "$ubidev" ] && for vol in ubi_rootfs ubi_fhapp ubi_flagA ubi_flagB; do
		[ -n "$(nand_find_volume "$ubidev" "$vol")" ] && \
			ubirmvol "/dev/$ubidev" -N "$vol"
	done

	ubimkvol() {
		case " $* " in
		*" -N $CI_KERNPART "*)
			command ubimkvol "$@" -n 0 -t static
			;;
		*)
			command ubimkvol "$@"
			;;
		esac
	}

	nand_do_upgrade "$1"
}

platform_check_image() {
	local board=$(board_name)

	case "$board" in
	fiberhome,sr1041y)
		nand_do_platform_check "$board" "$1"
		return $?
		;;
	chinamobile,gs3101|\
	dasan,h660gm-a-airtel|\
	dasan,h660gm-a-generic|\
	jiofiber,jcow407|\
	jiofiber,jcow414)
		return 0
		;;
	esac

	return 1
}

platform_do_upgrade() {
	local board=$(board_name)

	case "$board" in
	chinamobile,gs3101|\
	dasan,h660gm-a-airtel|\
	dasan,h660gm-a-generic|\
	jiofiber,jcow407|\
	jiofiber,jcow414)
		CI_KERNPART="tclinux_kernel"
		nand_do_upgrade "$1"
		;;
	fiberhome,sr1041y)
		sr1041y_do_upgrade "$1"
		;;
	esac
}
