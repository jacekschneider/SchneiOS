#!/bin/sh
runqemu qemuarm64 schneios-image-core slirp snapshot \
qemuparams="-m 4096" \
bootparams="vconsole.font=latarcyrheb-sun32 SYSTEMD_COLORS=1 systemd.show_status=yes"
