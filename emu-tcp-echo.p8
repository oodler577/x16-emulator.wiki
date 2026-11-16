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
