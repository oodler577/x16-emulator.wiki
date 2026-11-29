# Set up emulator networking

Use [serial/network overlay 0.2.1](https://github.com/oodler577/x16-emulator/releases/tag/serial-network-v0.2.1) with
the Commander X16 R49 ROM. The overlay replaces the emulator executable and
adds a host network bridge for the emulated serial card.

## Windows x86-64

1. Download **x16emu-serial-network-windows-x86_64.zip** from the 0.2.1 release.
2. Extract the complete ZIP over a copy of a clean R49 installation. Keep
   all supplied DLLs and `curl-ca-bundle.crt` beside `x16emu.exe`.
3. Keep the R49 **rom.bin** in that folder. The archive does not include an X16 ROM.
4. Double-click **start-serial-network.bat**.

From PowerShell in that folder, the equivalent command is:

```powershell
.\x16emu.exe -rom rom.bin -serialcard
```

There is no need to install MSYS2 or a compiler just to run the release.

## Linux x86-64

Download **x16emu-serial-network-linux-x86_64.tar.gz** and extract it into its own
folder. This build targets Ubuntu 24.04-compatible x86-64 systems. Install its runtime libraries
if needed:

```sh
sudo apt install libsdl2-2.0-0 libcurl4t64 libssh2-1t64
tar -xzf x16emu-serial-network-linux-x86_64.tar.gz -C /path/to/new-folder
cd /path/to/new-folder
cp /path/to/your/rom.bin .
./start-serial-network.sh
```

The direct command is:

```sh
./x16emu -rom rom.bin -serialcard
```

If an extraction tool discarded executable permissions:

```sh
chmod +x x16emu start-serial-network.sh
```

## Gameplay and networking

For ordinary gameplay, launch the overlay executable without `-serialcard`.
In X16 For All Time, explicitly uncheck **Serial Card** for that launch. The
emulator skips serial update, interrupt, and I/O calls when the card is off.
The supplied networking and Gopher launch scripts enable the card.

The second UART options `-serial2` and `-serial2-device` require
`-serialcard`. They can appear before or after it.

## Settings for the first test

| Setting | Value |
|---|---|
| Card option | -serialcard |
| Modem/network UART | $9FE0 |
| Second UART | $9FE8; optional COM/tty or TCP serial bridge |
| UART baud | 115200 |
| Baud divisor | 8 |
| Framing | 8 data bits, no parity, 1 stop bit |
| Flow control | RTS/CTS |
| Terminal text mode | ASCII |
| Initial emulator clock | Default; leave -warp off for manual testing |

Networking is disabled unless -serialcard is present. Start with the default
address. An alternate slot can be selected with -serialcard 9fc0, but all guest
software must then use that base. Avoid overlapping the MIDI card or emulator
registers.

## Which computer supplies networking?

The host running the emulator supplies DNS and TCP. When you run the Windows
emulator on your PC, **127.0.0.1 means that Windows PC**, not the Linux development
VM. Run the echo server on the same computer for the simplest test.

No real Wi-Fi SSID, password, NAT adapter, or VM bridge setup is involved.
`AT+CONFIG` is a clearly labeled Wi-Fi **MOCK**, using the host network bridge.
Continue with the [ROMTERM manual test](ROMTERM-Manual-Test).

## Bundled Gopher browser

Run `start-gopher.bat` (Windows) or `sh start-gopher.sh` (Linux). Both the PRG
and `x16net.bin` are included; see [Gopher demo](Gopher-Demo).
