#!/bin/sh
bootargs="bootparams=vconsole.font=latarcyrheb-sun32 SYSTEMD_COLORS=1 systemd.show_status=yes"
case "${1:-}" in
    --windowed)
        exec runqemu qemuarm64 schneios-image-core slirp snapshot "$bootargs" \
            qemuparams="-m 4096 -smp 4"
        ;;
    "") ;;
    *) echo "Usage: $0 [--windowed]" >&2; exit 2 ;;
esac

# gl stops runqemu forcing SDL software rendering. With novga we supply
# the display ourselves, so SDL can select its renderer without guest GL.
exec runqemu qemuarm64 schneios-image-core slirp snapshot gl novga "$bootargs" \
    qemuparams="-m 4096 -smp 4 -device virtio-gpu-pci -display sdl,full-screen=on,show-cursor=on"
