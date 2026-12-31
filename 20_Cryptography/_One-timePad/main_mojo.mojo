# Rosetta Code: One-time pad - https://rosettacode.org/wiki/One-time_pad
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
from std.os import remove

comptime PAD = "rsc/pad.1tp"          # the task's Wikipedia example pad (never changed)
comptime COPY = "otp_demo.1tp"    # temporary working copy, deleted at the end
comptime MESSAGE = "SEND MORE MONEY TO THE OLD MILL AT NOON"


def letters(s: String) -> String:
    """Keep only the letters A-Z (whitespace and the '-' used mark are ignored)."""
    var out = String()
    for b in s.upper().as_bytes():
        if b >= 65 and b <= 90:
            out += chr(Int(b))
    return out


def shift(text: String, key: String, sign: Int) -> String:
    """Vigenere-style letter addition: sign +1 encrypts, -1 decrypts."""
    var t = text.as_bytes()
    var k = key.as_bytes()
    var out = String()
    for i in range(min(len(t), len(k))):
        out += chr((Int(t[i]) - 65 + sign * (Int(k[i]) - 65) + 26) % 26 + 65)
    return out


def read_lines(path: String) raises -> List[String]:
    var text: String
    with open(path, "r") as fd:
        text = fd.read()
    var parts = text.split("\n")
    var lines = List[String]()
    for i in range(len(parts) - 1):
        lines.append(String(parts[i]))
    return lines^


def write_lines(path: String, lines: List[String]) raises:
    var text = String()
    for l in lines:
        text += l + "\n"
    with open(path, "w") as fd:
        fd.write(text)


def use_key(mut lines: List[String]) raises -> Int:
    """Use the next unused pad line: return its index and mark it used with '-'."""
    for i in range(len(lines)):
        if lines[i].startswith(" "):
            var rest = String(lines[i][byte=1:])
            lines[i] = "-" + rest
            return i
    raise Error("pad is all used up")


def main() raises:
    var padlines = read_lines(PAD)
    write_lines(COPY, padlines)
    var lines = read_lines(COPY)
    var used = 0
    for l in lines:
        if l.startswith("-"):
            used += 1
    print(t"Pad copy {COPY}: {len(lines)} lines, {used} used")

    var plain = letters(MESSAGE)
    print("Message    :", MESSAGE)
    print("Plaintext  :", plain)

    var idx = use_key(lines)
    var key = String(letters(lines[idx])[byte=0:plain.byte_length()])
    print("Pad line   :", idx + 1)
    print("Key letters:", key)
    var cipher = shift(plain, key, 1)
    print("Ciphertext :", cipher)
    write_lines(COPY, lines)

    print("Pad copy after encryption:")
    for l in read_lines(COPY):
        print(l.rstrip())

    # The receiver's side: the same pad line, now marked used, decrypts the message.
    lines = read_lines(COPY)
    key = String(letters(lines[idx])[byte=0:cipher.byte_length()])
    print("Decrypted  :", shift(cipher, key, -1))

    remove(COPY)
    print("Pad copy deleted.")
