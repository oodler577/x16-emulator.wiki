# BASIC examples

These are ASCII BASIC source listings, not tokenized PRGs. Paste the numbered
lines at the BASIC READY prompt or use the emulator's -bas option.

## UART/modem probe

[Download emu-modem-probe.bas](https://raw.githubusercontent.com/wiki/oodler577/x16-emulator/emu-modem-probe.bas).
Launch on Windows:

```powershell
.\x16emu.exe -rom rom.bin -serialcard -bas emu-modem-probe.bas -run
```

On Linux use ./x16emu with the same arguments. Expect the modem identification
and BASIC MODEM TEST OK.

```basic
10 REM SERIAL-NETWORK EMULATOR MODEM PROBE
20 B=40928
30 POKE B+3,128:POKE B,8:POKE B+1,0
40 POKE B+3,3:POKE B+2,135:POKE B+4,39:POKE B+1,0
50 C$="ATE0Q0F0R0"+CHR$(13):GOSUB 1000:GOSUB 2000
60 C$="ATI"+CHR$(13):GOSUB 1000:GOSUB 2000
70 PRINT:PRINT "BASIC MODEM TEST OK":END
1000 FOR I=1 TO LEN(C$)
1010 T=0
1020 IF (PEEK(B+5) AND 32)<>0 THEN 1040
1030 T=T+1:IF T<30000 THEN 1020
1035 PRINT "TRANSMIT TIMEOUT":STOP
1040 POKE B,ASC(MID$(C$,I,1))
1050 NEXT I:RETURN
2000 M=0:T=0:R$="OK"+CHR$(13)
2010 IF (PEEK(B+5) AND 1)=0 THEN 2050
2020 V=PEEK(B):PRINT CHR$(V);:T=0
2030 IF V=ASC(MID$(R$,M+1,1)) THEN M=M+1:GOTO 2040
2035 M=0
2040 IF M=3 THEN RETURN
2045 GOTO 2010
2050 T=T+1:IF T<30000 THEN 2010
2060 PRINT "RECEIVE TIMEOUT":STOP
```

## TCP echo from BASIC

First start [the host echo server](https://raw.githubusercontent.com/wiki/oodler577/x16-emulator/host-echo-server.py) on the same
computer as the emulator. Then [download this listing](https://raw.githubusercontent.com/wiki/oodler577/x16-emulator/emu-tcp-echo.bas)
and launch:

```powershell
.\x16emu.exe -rom rom.bin -serialcard -bas emu-tcp-echo.bas -run
```

Expect CONNECT, HOST ECHO READY, HELLO FROM BASIC, and BASIC TCP ECHO TEST OK.
This program drops DTR after verifying the echoed message. It checks for
CONNECT separately from an OK command result and waits for the server greeting
before sending its message.

```basic
10 REM TCP ECHO THROUGH THE EMULATED SERIAL CARD
20 B=40928
30 POKE B+3,128:POKE B,8:POKE B+1,0
40 POKE B+3,3:POKE B+2,135:POKE B+4,39:POKE B+1,0
50 C$="ATE0Q0F0R0S63=2"+CHR$(13):R$="OK"+CHR$(13)
60 GOSUB 1000:GOSUB 2000
70 C$="ATD"+CHR$(34)+"127.0.0.1:2323"+CHR$(34)+CHR$(13)
80 R$="CONNECT"+CHR$(13):GOSUB 1000:GOSUB 2000
90 R$="HOST ECHO READY"+CHR$(13)+CHR$(10):GOSUB 2000
100 C$="HELLO FROM BASIC"+CHR$(13)+CHR$(10):R$=C$
110 GOSUB 1000:GOSUB 2000
120 POKE B+4,38:T=0
130 IF (PEEK(B+6) AND 128)=0 THEN 160
140 T=T+1:IF T<30000 THEN 130
150 PRINT "DISCONNECT TIMEOUT":STOP
160 POKE B+4,39:PRINT:PRINT "BASIC TCP ECHO TEST OK":END
1000 FOR I=1 TO LEN(C$)
1010 T=0
1020 IF (PEEK(B+5) AND 32)<>0 THEN 1040
1030 T=T+1:IF T<30000 THEN 1020
1035 PRINT "TRANSMIT TIMEOUT":STOP
1040 POKE B,ASC(MID$(C$,I,1))
1050 NEXT I:RETURN
2000 M=0:T=0
2010 IF (PEEK(B+5) AND 1)=0 THEN 2050
2020 V=PEEK(B):PRINT CHR$(V);:T=0
2030 IF V=ASC(MID$(R$,M+1,1)) THEN M=M+1:GOTO 2040
2035 M=0
2040 IF M=LEN(R$) THEN RETURN
2045 GOTO 2010
2050 T=T+1:IF T<30000 THEN 2010
2060 PRINT "RECEIVE TIMEOUT":STOP
```

B=40928 is $9FE0. B+5 is line status: bit 0 means received data, bit 5 means
transmit FIFO empty. B+6 bit 7 reports carrier. Writing 38 ($26) to B+4 drops
DTR; writing 39 ($27) asserts it again with RTS/CTS enabled.
The loops stop on a bounded timeout. These are text demonstrations, not general
binary protocol parsers.

[Back to sample programs](Networking-Examples).
