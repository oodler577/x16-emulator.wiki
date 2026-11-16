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
