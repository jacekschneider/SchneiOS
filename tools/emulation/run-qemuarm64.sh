#!/bin/sh
set -eu

usage() {
    echo "Usage: $0 [--xterm | --terminal | --graphics]"
    echo "Default: full-screen xterm if available, otherwise the current terminal."
    echo "Set SCHNEIOS_FONT_SIZE to change the xterm font size (default 18)."
}

if [ "$#" -gt 1 ]; then
    usage >&2
    exit 2
fi

mode=${1:-auto}
case "$mode" in
    -h|--help) usage; exit 0 ;;
    auto|--xterm|--terminal|--graphics) ;;
    *) usage >&2; exit 2 ;;
esac

if ! command -v runqemu >/dev/null 2>&1; then
    echo "Run this launcher from an initialized Yocto shell." >&2
    exit 1
fi

set -- runqemu qemuarm64 schneios-image-core slirp snapshot
if [ "$mode" = --graphics ]; then
    exec "$@" qemuparams="-m 4096 -full-screen"
fi

# Pass SYSTEMD_COLORS to PID 1 via the kernel command line.
set -- "$@" nographic qemuparams="-m 4096" \
    bootparams="SYSTEMD_COLORS=1 systemd.show_status=yes systemd.log_target=console"

if [ "$mode" != --terminal ]; then
    if [ -n "${DISPLAY:-}" ] && command -v xterm >/dev/null 2>&1; then
        exec xterm -T "SchneiOS | qemuarm64" -fullscreen \
            -fa "DejaVu Sans Mono" -fs "${SCHNEIOS_FONT_SIZE:-18}" \
            -bg '#10151c' -fg '#e6edf3' -tn xterm-256color -sl 10000 \
            -e "$@"
    elif [ "$mode" = --xterm ]; then
        echo "Full-screen xterm requires xterm and an X11 DISPLAY. Try --terminal." >&2
        exit 1
    fi
fi

exec "$@"
