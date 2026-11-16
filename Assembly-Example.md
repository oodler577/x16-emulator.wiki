# 65C02 assembly example

Download [emu-modem-probe.asm](https://raw.githubusercontent.com/wiki/oodler577/x16-emulator/emu-modem-probe.asm) or the
[compiled emu-modem-probe-asm.prg](https://raw.githubusercontent.com/wiki/oodler577/x16-emulator/emu-modem-probe-asm.prg).
The source includes a BASIC SYS launcher, so use -prg and -run normally.

Assemble with 64tass:

```sh
64tass -a -B -o emu-modem-probe-asm.prg emu-modem-probe.asm
```

Run on Windows:

```powershell
.\x16emu.exe -rom rom.bin -serialcard -prg emu-modem-probe-asm.prg -run
```

Linux uses ./x16emu with the same arguments. Expect the bridge identification
and ASM MODEM TEST OK. Leave TEST_EXIT at its default zero; its optional setting
is only for automated test runs.

The program uses plain absolute hardware writes and waits for transmit-ready
before writing a byte. All waits have a poll budget. It uses no zero-page
variables; its string pointers are operands in writable RAM.

```asm
; 64tass: 64tass -a -B -o emu-modem-probe-asm.prg emu-modem-probe.asm
; Reference: David Murray's ROMTERM and TexElec's X16 card/programmer notes.
; https://texelec.com/product/commander-x16-serial-network-card/
.cpu "65c02"
.enc "ascii"
.cdef 0,127,0
.weak
TEST_EXIT = 0
.endweak
*=$0801
.word $080b, 1
.byte $9e
.text "2061"
.byte 0
.word 0
start:
    tsx
    stx saved_sp
    cld
    lda #$80
    sta $9fe3
    lda #8
    sta $9fe0
    stz $9fe1
    lda #3
    sta $9fe3
    lda #$87
    sta $9fe2
    lda #$27
    sta $9fe4
    stz $9fe1
    ldx #<setup
    ldy #>setup
    jsr send_string
    jsr reply
    ldx #<query
    ldy #>query
    jsr send_string
    jsr reply
    ldx #<success
    ldy #>success
    jsr print
done:
.if TEST_EXIT
    jmp $ffff
.else
    rts
.endif
send_string:
    stx read_command+1
    sty read_command+2
send_next:
read_command:
    lda $ffff
    beq send_done
    sta outgoing
    jsr reset_budget
tx_wait:
    jsr tick
    lda $9fe5
    and #$20
    beq tx_wait
    lda outgoing
    sta $9fe0
    inc read_command+1
    bne send_next
    inc read_command+2
    bra send_next
send_done:
    rts
reply:
    stz matched
rx_next:
    jsr reset_budget
rx_wait:
    jsr tick
    lda $9fe5
    and #1
    beq rx_wait
    lda $9fe0
    sta received
    jsr $ffd2
    ldx matched
    lda received
    cmp ending,x
    bne mismatch
    inc matched
    lda matched
    cmp #3
    bne rx_next
    rts
mismatch:
    stz matched
    bra rx_next
reset_budget:
    stz budget
    stz budget+1
    lda #8
    sta budget+2
    rts
tick:
    lda budget
    bne low
    lda budget+1
    bne middle
    lda budget+2
    beq timeout
    dec budget+2
middle:
    dec budget+1
low:
    dec budget
    rts
timeout:
    ldx #<error
    ldy #>error
    jsr print
    ldx saved_sp
    txs
    jmp done
print:
    stx print_char+1
    sty print_char+2
print_next:
print_char:
    lda $ffff
    beq print_done
    jsr $ffd2
    inc print_char+1
    bne print_next
    inc print_char+2
    bra print_next
print_done:
    rts
setup: .text "ATE0Q0F0R0"
    .byte 13,0
query: .text "ATI"
    .byte 13,0
ending: .text "OK"
    .byte 13
success: .byte 13
    .text "ASM MODEM TEST OK"
    .byte 13,0
error: .byte 13
    .text "MODEM TIMEOUT"
    .byte 13,0
saved_sp: .byte 0
outgoing: .byte 0
received: .byte 0
matched: .byte 0
budget: .fill 3,0
```

## Extending this into a raw TCP client

The modem probe waits for OK followed by CR. A dial is different: send
ATD"127.0.0.1:2323" followed by CR, then consume CONNECT followed by CR and the
host server's greeting. Start the [echo server](ROMTERM-Manual-Test) first.
Do not reuse the probe's OK-only matcher unchanged for a dial.

For raw streaming with no modem text mixed into data, prepare the modem, send
ATQ1D"host:port", watch carrier in $9FE6 bit 7, then use $9FE0 for byte I/O.
After sending a byte, $9FE5 bit 5 is THRE; before receiving, bit 0 is DR.
Drop DTR by changing $9FE4 from $27 to $26, and wait for carrier to clear.

Alternatively use the [x16net release](https://github.com/retrodores/x16net/releases)
and its documented assembly interface. Load x16net.bin at $8000, reserve its
memory, and use the fixed JSR entry points in x16net.inc. The ABI document in the
package describes registers, carry flags, partial counts and bounded timeouts.

[Back to sample programs](Networking-Examples).
