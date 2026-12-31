# Rosetta Code: One-time pad - https://rosettacode.org/wiki/One-time_pad
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Changed (D36): rewritten as a fixed, non-interactive demo on the task's example pad; the menu version is in git history.
# Key use follows the Rosetta Code Python solution (use_key marks the next unused pad line with "-").
import os
import re
import shutil

PAD = "rsc/pad.1tp"          # the task's Wikipedia example pad (never changed)
COPY = "otp_demo.1tp"    # temporary working copy, deleted at the end
MESSAGE = "SEND MORE MONEY TO THE OLD MILL AT NOON"


def letters(s):
    """Keep only the letters A-Z (whitespace and the '-' used mark are ignored)."""
    return re.sub(r"[^A-Z]", "", s.upper())


def shift(text, key, sign):
    """Vigenere-style letter addition: sign +1 encrypts, -1 decrypts."""
    return "".join(chr((ord(c) - 65 + sign * (ord(k) - 65)) % 26 + 65) for c, k in zip(text, key))


def read_lines(path):
    with open(path, newline="") as fd:
        return fd.read().split("\n")[:-1]


def write_lines(path, lines):
    with open(path, "w", newline="") as fd:
        fd.write("\n".join(lines) + "\n")


def use_key(lines):
    """Use the next unused pad line: return its index and mark it used with '-'."""
    for i, line in enumerate(lines):
        if line.startswith(" "):
            lines[i] = "-" + line[1:]
            return i
    raise SystemExit("pad is all used up")


shutil.copyfile(PAD, COPY)
lines = read_lines(COPY)
used = sum(1 for l in lines if l.startswith("-"))
print(f"Pad copy {COPY}: {len(lines)} lines, {used} used")

plain = letters(MESSAGE)
print(f"Message    : {MESSAGE}")
print(f"Plaintext  : {plain}")

idx = use_key(lines)
key = letters(lines[idx])[:len(plain)]
print(f"Pad line   : {idx + 1}")
print(f"Key letters: {key}")
cipher = shift(plain, key, 1)
print(f"Ciphertext : {cipher}")
write_lines(COPY, lines)

print("Pad copy after encryption:")
for line in read_lines(COPY):
    print(line.rstrip())

# The receiver's side: the same pad line, now marked used, decrypts the message.
lines = read_lines(COPY)
key = letters(lines[idx])[:len(cipher)]
print(f"Decrypted  : {shift(cipher, key, -1)}")

os.remove(COPY)
print("Pad copy deleted.")
