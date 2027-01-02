#!/bin/sh
set -eu

params="-m 4096"
bootparams="vconsole.font=latarcyrheb-sun32 SYSTEMD_COLORS=1 systemd.show_status=yes"
# SLIRP otherwise advertises an IPv6 gateway even on IPv4-only hosts.
if ! ip -6 route show default 2>/dev/null | grep -q '^default'; then
    params="$params -set netdev.net0.ipv6=off"
fi

if [ -n "${DISPLAY:-}" ]; then
    # Supply GTK and the GPU explicitly so runqemu doesn't scale the desktop down.
    display=novga
    export FONTCONFIG_PATH=/etc/fonts
    params="$params -device virtio-gpu-pci -display gtk,show-cursor=on,zoom-to-fit=off"
    bootparams="$bootparams video=Virtual-1:1920x1080@60"
    # Keep the existing USB tablet and share only the text clipboard.
    params="$params -device virtio-serial-pci"
    params="$params -chardev qemu-vdagent,id=clipboard,clipboard=on,mouse=off"
    params="$params -device virtserialport,chardev=clipboard,name=com.redhat.spice.0"
else
    # A container without X11 can still use the host terminal's copy/paste.
    display=nographic
fi

exec runqemu qemuarm64 schneios-image-core slirp snapshot "$display" \
    qemuparams="$params" bootparams="$bootparams"
