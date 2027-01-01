#!/bin/sh
case "${1:-}" in
    ""|--windowed) ;;
    *) echo "Usage: $0 [--windowed]" >&2; exit 2 ;;
esac

exec runqemu qemuarm64 schneios-image-core slirp snapshot \
    qemuparams="-m 4096" \
    bootparams="quiet vconsole.font=latarcyrheb-sun32 SYSTEMD_COLORS=1 systemd.show_status=error"
