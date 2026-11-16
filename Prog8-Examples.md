# Prog8 examples

## UART/modem probe without a separate library

Download [the source](https://raw.githubusercontent.com/wiki/oodler577/x16-emulator/emu-modem-probe.p8) or the
[compiled PRG](https://raw.githubusercontent.com/wiki/oodler577/x16-emulator/emu-modem-probe.prg).
This example directly accesses the UART registers. It has no x16net binary dependency.
It selects 115200/8N1/RTS-CTS, queries ATI and prints PROG8 MODEM TEST OK.

Build with Prog8 (checked with 14.0-BETA3 and 64tass):

```sh
prog8c -target cx16 emu-modem-probe.p8
```

Run on Windows:

```powershell
.\x16emu.exe -rom rom.bin -serialcard -prg emu-modem-probe.prg -run
```

On Linux use ./x16emu with the same arguments.

```text
%encoding iso
%import textio

; Emulator UART example. Direct register access; no x16net binary required.
; Reference hardware and ROMTERM: https://texelec.com/product/commander-x16-serial-network-card/
main {
    sub start() {
        txt.iso()
        @($9fe3) = $80
        @($9fe0) = 8
        @($9fe1) = 0
        @($9fe3) = 3
        @($9fe2) = $87
        @($9fe4) = $27
        @($9fe1) = 0
        if not send("ATE0Q0F0R0\r") or not reply() {
            txt.print("\nmodem setup timeout\n")
            return
        }
        if not send("ATI\r") or not reply() {
            txt.print("\nmodem query timeout\n")
            return
        }
        txt.print("\nPROG8 MODEM TEST OK\n")
    }

    sub send(str command) -> bool {
        ubyte index = 0
        while command[index] != 0 {
            uword polls = 0
            while @($9fe5) & $20 == 0 {
                polls++
                if polls == 0 { return false }
            }
            @($9fe0) = command[index]
            index++
        }
        return true
    }

    sub reply() -> bool {
        str ending = "OK\r"
        ubyte matched = 0
        uword polls = 0
        repeat {
            if @($9fe5) & 1 != 0 {
                ubyte value = @($9fe0)
                polls = 0
                txt.chrout(value)
                if value == ending[matched] {
                    matched++
                    if matched == 3 { return true }
                } else {
                    matched = 0
                }
            } else {
                polls++
                if polls == 0 { return false }
            }
        }
    }
}
```

## TCP echo using pure x16net bindings

1. Start [host-echo-server.py](https://raw.githubusercontent.com/wiki/oodler577/x16-emulator/host-echo-server.py) on the emulator host.
2. Download an [x16net release](https://github.com/retrodores/x16net/releases).
3. Put x16net.bin in the emulator's host-filesystem root. Keep the library at
   $8000; the source reserves that region with %memtop $8000.
4. Download [this source](https://raw.githubusercontent.com/wiki/oodler577/x16-emulator/emu-tcp-echo.p8) or its
   [compiled PRG](https://raw.githubusercontent.com/wiki/oodler577/x16-emulator/emu-tcp-echo.prg).
5. For a source build, put x16net.p8 on Prog8's source path:

```sh
prog8c -target cx16 -srcdirs /path/to/x16net/prog8 emu-tcp-echo.p8
```

Then launch, replacing the example filesystem path with your own:

```powershell
.\x16emu.exe -rom rom.bin -serialcard -fsroot C:\x16\network-demo -prg C:\x16\network-demo\emu-tcp-echo.prg -run
```

Linux:

```sh
./x16emu -rom rom.bin -serialcard -fsroot /path/to/network-demo -prg /path/to/network-demo/emu-tcp-echo.prg -run
```

Expect HOST ECHO READY, HELLO FROM PROG8, and PROG8 TCP ECHO TEST OK.
The binding module contains declarations for the binary interface; the standalone
binary performs networking. The host echo server's initial greeting is checked,
and each returned message byte is compared before disconnecting with DTR.

```text
%encoding iso
%import textio
%import diskio
%import x16net
%memtop $8000

; Run host-echo-server.py on the same computer as the emulator first.
; x16net reference credits: David Murray's ROMTERM and TexElec's X16 card.
main {
    str endpoint = "127.0.0.1:2323"
    str banner = "HOST ECHO READY\r\x0a"
    str message = "HELLO FROM PROG8\r\x0a"
    ubyte result
    bool failed

    sub start() {
        txt.iso()
        if diskio.load_raw("x16net.bin", $8000) == 0 {
            txt.print("could not load x16net.bin\n")
            return
        }
        result, failed = x16net.init(4, $9fe0)
        if failed { error() return }
        result, failed = x16net.prepare()
        if failed { error() return }
        result, failed = x16net.connect(endpoint)
        if failed { error() return }
        ubyte i = 0
        while banner[i] != 0 {
            if not get() { error() return }
            if result != banner[i] { txt.print("unexpected server banner\n") return }
            txt.chrout(result)
            i++
        }
        i = 0
        while message[i] != 0 {
            if not put(message[i]) { error() return }
            if not get() { error() return }
            if result != message[i] { txt.print("echo mismatch\n") return }
            txt.chrout(result)
            i++
        }
        result, failed = x16net.disconnect()
        if failed { error() return }
        result, failed = x16net.shutdown()
        if failed { error() return }
        txt.print("\nPROG8 TCP ECHO TEST OK\n")
    }

    sub put(ubyte value) -> bool {
        uword polls = 0
        repeat {
            result, failed = x16net.put_byte(value)
            if not failed { return true }
            if result != x16net.ERR_AGAIN { return false }
            polls++
            if polls == 0 { return false }
        }
    }

    sub get() -> bool {
        uword polls = 0
        repeat {
            result, failed = x16net.get_byte()
            if not failed { return true }
            if result != x16net.ERR_AGAIN { return false }
            polls++
            if polls == 0 { return false }
        }
    }

    sub error() {
        txt.print("\nx16net error ")
        txt.print_ub(result)
        txt.nl()
    }
}
```

[Back to sample programs](Networking-Examples).

Wire strings use explicit `\x0a` for LF because Prog8 maps `\n` to the target's text newline (CR on X16). TCP bytes must be explicit.
