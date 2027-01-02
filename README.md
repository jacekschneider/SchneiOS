<p align="left">
  <img src="assets/schneios-logo.svg" alt="SchneiOS logo — an angular S inside cyan rings" width="180" height="180">
</p>

# SchneiOS

**Embedded Linux. Built for your hardware.**

SchneiOS is a custom embedded Linux distribution built with Yocto/OpenEmbedded,
bringing tailored Linux images to hardware across vendors and custom designs
worldwide, demonstrated on Raspberry Pi and Xilinx platforms.

Supported platforms are:

- Raspberry Pi 4
- Zynq-7010-1C

## QEMU ARM64

Use the matching `meta-schneios` QEMU changes and rebuild both the emulator
and guest. In the initialized SchneiOS build container as `schneios-creator`,
with `MACHINE = "qemuarm64"` and `DISTRO = "schneios"`, run

```sh
bitbake qemu-helper-native schneios-image-core
/project/tools/emulation/run-qemuarm64.sh
```

With an authorized X11 or XWayland display available to the container
through `DISPLAY`, the launcher opens GTK and shares the host text clipboard
with Weston. Use **Ctrl+Shift+C** and **Ctrl+Shift+V** in Weston Terminal.
Only share the clipboard with a trusted guest. QEMU 10.2 marks GTK clipboard
support as experimental.

The default PowerShell container launch does not forward a display.
Without `DISPLAY`, the launcher uses the serial console and the host
terminal's copy and paste shortcuts. To select this mode explicitly, run
`DISPLAY= /project/tools/emulation/run-qemuarm64.sh`.

Both modes use QEMU user networking (SLIRP). The guest gets a private DHCP
address, gateway and DNS through the container's network. It does not share
the host's IP address. Check the guest with `networkctl status eth0`,
`ip route` and `resolvectl query example.com`. Snapshot mode discards guest
disk changes on exit.

## License

Project-owned content is licensed under [MITNC-1.1](LICENSE). Separately
licensed files and third-party components retain their own license terms and
notices. Previously published versions remain available under their original
licenses. MITNC-1.1 is source-available and is not an OSI open-source license.
