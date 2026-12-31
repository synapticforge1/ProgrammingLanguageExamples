# Rosetta Code: One-time pad - https://rosettacode.org/wiki/One-time_pad
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const PAD = "rsc/pad.1tp"          # the task's Wikipedia example pad (never changed)
const COPY = "otp_demo.1tp"     # temporary working copy, deleted at the end
const ALPHA = "ABCDEFGHIJKLMNOPQRSTUVWXYZ"
const MESSAGE = "SEND MORE MONEY TO THE OLD MILL AT NOON"

# Keep only the letters A-Z (whitespace and the '-' used mark are ignored).
def letters [s: string] {
    $s | str upcase | str replace --all --regex '[^A-Z]' ''
}

# Vigenere-style letter addition: sign +1 encrypts, -1 decrypts.
def shift [text: string, key: string, sign: int] {
    let t = ($text | split chars | each {|c| ($ALPHA | str index-of $c) })
    let k = ($key | split chars | each {|c| ($ALPHA | str index-of $c) })
    $t | zip $k | each {|p|
        let v = (($p.0 + $sign * $p.1) mod 26 + 26) mod 26
        $ALPHA | str substring $v..<($v + 1)
    } | str join ""
}

def read-lines [path: string] {
    open --raw $path | str trim --right --char "\n" | split row "\n"
}

def write-lines [path: string, lines: list<string>] {
    ($lines | str join "\n") + "\n" | save --force --raw $path
}

cp $PAD $COPY
mut lines = (read-lines $COPY)
let used = ($lines | where {|l| $l | str starts-with "-" } | length)
print $"Pad copy ($COPY): ($lines | length) lines, ($used) used"

let plain = (letters $MESSAGE)
print $"Message    : ($MESSAGE)"
print $"Plaintext  : ($plain)"

# Use the next unused pad line: find its index and mark it used with '-'.
let idx = ($lines | enumerate | where {|e| $e.item | str starts-with " " } | first | get index)
let n = ($plain | str length)
let key = (letters ($lines | get $idx) | str substring 0..<$n)
$lines = ($lines | update $idx {|l| "-" + ($l | str substring 1..) })
print $"Pad line   : ($idx + 1)"
print $"Key letters: ($key)"
let cipher = (shift $plain $key 1)
print $"Ciphertext : ($cipher)"
write-lines $COPY $lines

print "Pad copy after encryption:"
for line in (read-lines $COPY) {
    print ($line | str trim --right)
}

# The receiver's side: the same pad line, now marked used, decrypts the message.
let lines2 = (read-lines $COPY)
let key2 = (letters ($lines2 | get $idx) | str substring 0..<$n)
print $"Decrypted  : (shift $cipher $key2 (-1))"

rm $COPY
print "Pad copy deleted."
