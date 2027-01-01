#!/bin/sh
runqemu qemuarm64 schneios-image-core slirp snapshot qemuparams="-m 4096 -smp 4 -full-screen"
