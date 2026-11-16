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
