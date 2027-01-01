#!/bin/sh
font="bootparams=vconsole.font=latarcyrheb-sun32"
case "${1:-}" in
    --windowed)
        exec runqemu qemuarm64 schneios-image-core slirp snapshot "$font" \
            qemuparams="-m 4096 -smp 4"
        ;;
    "") ;;
    *) echo "Usage: $0 [--windowed]" >&2; exit 2 ;;
esac

# gl stops runqemu forcing SDL software rendering. With novga we supply
# the display ourselves, so SDL can select its renderer without guest GL.
exec runqemu qemuarm64 schneios-image-core slirp snapshot gl novga "$font" \
    qemuparams="-m 4096 -smp 4 -device virtio-gpu-pci -display sdl,full-screen=on,show-cursor=on"
