# Emulator networking

Set up the **serial-network emulator**, check it with **David Murray's ROMTERM**,
and try small **Prog8, BASIC, and assembly** programs.

1. [Install and launch networking](Networking-Setup).
2. [Test it manually with ROMTERM](ROMTERM-Manual-Test).
3. [Try the sample programs](Networking-Examples).
4. [Troubleshoot a failed test](Networking-Troubleshooting).

Downloads:

* [Emulator preview releases: Windows and Linux](https://github.com/oodler577/x16-emulator/releases)
* [x16net library releases](https://github.com/retrodores/x16net/releases)
* [TexElec card page and ROMTERM download](https://texelec.com/product/commander-x16-serial-network-card/)

The emulator presents a serial card at **$9FE0/$9FE8**. Its modem uses the host
computer's network connection. You do not need a physical card, Wi-Fi setup,
VirtualBox adapter, or separate networking service to use it.

This wiki is limited to setting up and exercising emulator networking.
