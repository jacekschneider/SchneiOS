#!/bin/sh
# Skip runqemu's later -display option and supply the ARM virt GPU explicitly.
runqemu qemuarm64 schneios-image-core slirp snapshot novga \
    qemuparams="-m 4096 -smp 4 -device virtio-gpu-pci -display sdl,full-screen=on,show-cursor=on"
