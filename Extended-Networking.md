# Extended networking commands (preview 0.2.0)

## Host bridge and mock Wi-Fi

**This is a host network bridge, not an ESP32 firmware image or a Wi-Fi radio.**
`ATI`, `ATI2`, `ATI3`, `ATW` and `AT+CONFIG` identify the Wi-Fi interface as a
**MOCK**. `ATW"label,password"` changes only a mock SSID label; no Wi-Fi connection
is made and no password is saved. The configuration menu offers bridge status
and a mock label. Your host's network routing and DNS provide connectivity.
No credentials or real Wi-Fi settings are needed for ordinary TCP connections.

## ROMTERM commands

Set ROMTERM to $9FE0, 115200, RTS/CTS and ASCII. For ANSI services, choose the
appropriate ROMTERM display mode as well. Basic command examples:

| Command | Behavior |
| --- | --- |
| `AT`, `ATI` | Test the command interpreter; identify the bridge |
| `AT+CONFIG`, `ATW`, `ATI3` | Clearly labeled mock Wi-Fi setup/status |
| `ATD"host:port"` | Raw TCP stream |
| `ATDT"host:port"` | Telnet stream with option negotiation |
| `ATS62=1` / `ATS62=0` | Enable / disable Telnet as the default for dialing |
| `ATDS"host:port"` | TLS stream with certificate/hostname verification |
| `ATDS"user:password@host:port"` | SSH shell (password authentication) |
| `ATC`, `ATC0` | Current connection and listener information |
| `ATO` or `ATD` | Resume the current stream after escaping |
| `ATH` | Disconnect; retain a configured listener |
| `ATA2323` | Start an incoming TCP listener on port 2323 |
| `ATA` | Answer the pending call |
| `ATS0=1S41=1A2323` | Listen and automatically enter a stream on the first ring |
| `ATN0`, `ATN1` | Stop the listener |
| `ATZ` | Disconnect, stop listeners and reset volatile settings |

Pause for at least one second, send `+++`, then pause for one second to return
to command mode while keeping carrier. `ATO` resumes. `S2` selects the escape
byte; values >=128 disable recognition. `S12` is the guard interval in 20 ms
units. Unguarded plus signs remain payload. DTR hangup remains available with
`S63=2` (or OPA with `S63=3`). `Q1` suppresses result messages for binary transfers;
DCD then reports carrier. Restart the emulator between unrelated guest programs.

The initialization string used by x16net remains supported, including raw mode,
quiet mode, flow control, ASCII and the supported profile pin-register settings.
`&W` remains a volatile compatibility acknowledgment; settings are not persisted.
Unknown commands return `ERROR`, rather than pretending to support ESP32 features.
`I1`/`I5` show implemented settings. `I6` labels its synthetic MAC as a mock.

### Telnet

IAC commands are consumed, literal $FF is escaped, and fragmented commands are
handled across UART reads. Negotiation supports binary mode, echo,
suppress-go-ahead, VT100 terminal type and 80x25 window size; unsupported options
are refused. Raw TCP mode continues to preserve every byte. Terminal rendering
belongs to ROMTERM or the guest application, not to the network bridge.

### TLS and SSH trust

TLS uses libcurl's certificate and hostname verification. On Windows, the bundled
`curl-ca-bundle.crt` is found beside the executable. For a private/test CA, set
`X16_SERIAL_CA_FILE` to a PEM trust file before launching the emulator.

SSH uses libssh2, requests a VT100 PTY, and verifies the host key against OpenSSH
`known_hosts` before transmitting a password. It reads `~/.ssh/known_hosts` (or
`USERPROFILE` when HOME is absent on Windows). Set `X16_SERIAL_KNOWN_HOSTS` to use
another file. Add the server's independently verified key to that file first.
An unknown/mismatched host key, failed authentication or invalid certificate
returns `NO ANSWER`; it does not fall back to an insecure connection.

### Downloads with AT&G

```text
AT&G"http://host:port/path"
AT&G"https://host/path"
AT&G"host:port/path"
```

HTTP, HTTPS, FTP, FTPS and Gopher URLs use libcurl, with at most five redirects.
Without a scheme, HTTP is assumed. The worker caches up to **16 MiB**, bounded by
a 60-second request timeout. Failed/truncated HTTP transfers produce `ERROR`.
This implementation buffers before delivering the file even with S45=3.

S45 chooses the Zimodem output format:

* `S45=0`: `[ 0 length sum8 ]` plus EOL, followed by exact binary data.
* `S45=1`: hexadecimal header and data, 39 bytes per output line.
* `S45=2`: decimal header fields and one decimal byte per line.
* `S45=3`: `[ 0 length ]` plus EOL, followed by exact binary data.

A final `OK` follows a completed transfer unless quiet mode is enabled. ASCII
Ctrl+C cancels. RTS/CTS preserves output backpressure. The hardware firmware's
flash, SD card, packet-number variants, XON/XOFF and programmable packet
transformations are not emulated.

### Incoming connections

Listeners bind **127.0.0.1 by default**. To accept connections from another machine,
set `X16_SERIAL_BIND` to a particular host interface address (or `0.0.0.0`) before
launch. The host firewall must allow that port. Merely enabling `-serialcard`
does not create a listener: a guest must issue `ATAport`.

The model supports one active network connection and one configured listener.
`RING`, RI, manual answer and S0 auto-answer are modeled. A listener rearms after
disconnect; it cannot accept another connection while the first is active.
S41 is accepted; incoming connections use stream mode in this bridge. There is
no multi-connection command-mode packet API.

### UDP extension

`ATDU"host:port"` is an **emulator extension**, not a claimed Zimodem command.
Each serial packet consists of a **two-byte big-endian payload length** followed
by one UDP datagram. Incoming datagrams use the same framing. Empty datagrams
are supported. The maximum payload is 8192 bytes. Oversized outgoing frames close
carrier; oversized incoming datagrams are discarded. Only the selected peer can
send into a connected UDP socket. UART flow control cannot make UDP reliable.

## Second UART

Port B can connect to either a host serial device or a TCP serial bridge:

```text
x16emu.exe -rom rom.bin -serialcard -serial2-device COM3
./x16emu -rom rom.bin -serialcard -serial2-device /dev/ttyUSB0
x16emu.exe -rom rom.bin -serialcard -serial2 127.0.0.1:2525
```

COM/tty operations run on the worker. Guest baud, framing, DTR/RTS and break are
applied where the host OS supports them; CTS/DSR/RI/DCD are read back. Common baud
rates through 921600 are supported on Linux when provided by termios. Unsupported
host settings leave the previous host configuration in place. Linux PTYs have
no physical modem pins and report a ready peer. The TCP bridge has ready modem
signals while connected. A disconnected second UART must be reattached by
restarting the emulator. With no attachment, it remains available for local
UART loopback. Physical electrical timing/error behavior is not simulated.

