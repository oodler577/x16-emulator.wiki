%encoding iso
%import textio
%import diskio
%import syslib
%import x16net
%memtop $8000

; Pure x16net bindings; standalone binary at $8000.
; Reference credits: David Murray's ROMTERM and TexElec's X16 card.
; https://texelec.com/product/commander-x16-serial-network-card/
main {
    str endpoint = "127.0.0.1:2323"
    str ping = "PING 00\r\x0a"
    str pong = "PONG 00\r\x0a"
    ubyte result
    bool failed

    sub start() {
        txt.iso()
        txt.print("X16NET PING / PYTHON PONG\n127.0.0.1:2323 - 10 exchanges\n\n")
        if diskio.load_raw("x16net.bin", $8000) == 0 {
            txt.print("could not load x16net.bin\n")
            finish()
            return
        }
        result, failed = x16net.init(4, $9fe0)
        if failed { error() finish() return }
        result, failed = x16net.set_timeout($80, 0)
        if failed { error() cleanup() finish() return }
        if exchange() {
            txt.print("\nPASS: 10 PING/PONG replies verified\n")
        } else {
            txt.print("\nFAIL: PING/PONG test incomplete\n")
        }
        cleanup()
        finish()
    }

    sub exchange() -> bool {
        result, failed = x16net.prepare()
        if failed { error() return false }
        result, failed = x16net.connect(endpoint)
        if failed { error() return false }
        ubyte sequence
        for sequence in 1 to 10 {
            ping[5] = '0' + sequence / 10
            ping[6] = '0' + sequence % 10
            pong[5] = ping[5]
            pong[6] = ping[6]
            txt.print("> ")
            txt.print(ping)
            ubyte i
            for i in 0 to 8 {
                if not put(ping[i]) { error() return false }
            }
            for i in 0 to 8 {
                if not get() { error() return false }
                if result != pong[i] {
                    txt.print("unexpected reply byte\n")
                    return false
                }
            }
            txt.print("< ")
            txt.print(pong)
            sys.wait(30)
        }
        return true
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

    sub cleanup() {
        result, failed = x16net.disconnect()
        result, failed = x16net.shutdown()
    }

    sub error() {
        txt.print("\nx16net error ")
        txt.print_ub(result)
        txt.nl()
    }

    sub finish() {
        txt.print("\nPress a key to return to BASIC.\n")
        void txt.waitkey()
    }
}
