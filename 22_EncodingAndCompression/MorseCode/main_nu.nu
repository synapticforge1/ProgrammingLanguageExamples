# Rosetta Code: Morse code - https://rosettacode.org/wiki/Morse_code
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Each distinct segment (dit, dah and the three silences) is generated once and reused: a segment depends only on its
# frequency and length, so the bytes are the same as generating it at every use.
const E_MS = 50      # element time in ms
const FREQ = 1280    # tone frequency in Hz
const RATE = 44100

const ASCII = r#'!"$'()+,-./0123456789:;=?@ABCDEFGHIJKLMNOPQRSTUVWXYZ[]_'#
const CODES = [
    "---." ".-..-." "...-..-" ".----." "-.--." "-.--.-" ".-.-." "--..--" "-....-" ".-.-.-" "-..-."
    "-----" ".----" "..---" "...--" "....-" "....." "-...." "--..." "---.." "----."
    "---..." "-.-.-." "-...-" "..--.." ".--.-."
    ".-" "-..." "-.-." "-.." "." "..-." "--." "...." ".." ".---" "-.-" ".-.." "--"
    "-." "---" ".--." "--.-" ".-." "..." "-" "..-" "...-" ".--" "-..-" "-.--" "--.."
    "-.--." "-.--.-" "..--.-"
]

# Integer-only samples (a triangle wave) as little-endian 16-bit bytes, so every language writes the same bytes.
def generate_segment [frequency: int, duration_ms: int] {
    let count = $RATE * $duration_ms // 1000
    0..<$count | each {|i|
        mut s = 0
        if $frequency != 0 {
            let p = ($i * $frequency) mod $RATE
            let q = if $p < 11025 { $p } else if $p < 33075 { 22050 - $p } else { $p - $RATE }
            $s = 2 * $q
        }
        let u = $s | bits and 65535
        [($u | bits and 255) ($u // 256)]
    } | flatten
}

# little-endian bytes of an integer
def put [v: int, n: int] {
    0..<$n | each {|i| ($v // (256 ** $i)) mod 256 }
}

def text_bytes [s: string] { $s | into binary | encode hex | parse --regex '(..)' | get capture0 | each {|h| $"0x($h)" | into int } }

def to_binary [bt: list, bytes: list] { $bytes | each {|b| $bt | get $b } | bytes collect }

let bt = 0..255 | each {|i| $i | into binary | bytes at 0..0 }
let dit = generate_segment $FREQ $E_MS
let dah = generate_segment $FREQ (3 * $E_MS)
let gap1 = generate_segment 0 $E_MS
let gap2 = generate_segment 0 (2 * $E_MS)
let gap4 = generate_segment 0 (4 * $E_MS)

let message = "The red fox chased the black sheep."
print $"Message: ($message)"
mut shown = ""
mut pieces = []
for word in ($message | str trim | str uppercase | split row ' ') {
    for ch in ($word | split chars) {
        let x = $ASCII | str index-of $ch
        let code = if $x < 0 { "?" } else { $CODES | get $x }
        $shown = $shown + $code + " "
        for element in ($code | split chars) {
            $pieces = $pieces | append [(if $element == "-" { $dah } else { $dit }) $gap1]  # gap inside a letter (1E)
        }
        $pieces = $pieces | append [$gap2]    # gap between letters (3E in all)
    }
    $pieces = $pieces | append [$gap4]        # gap between words (7E in all)
    $shown = $shown + "   "
}
print $shown

# RIFF/WAVE, PCM, 16-bit mono
let audio = $pieces | flatten
let data = $audio | length   # bytes of sample data
let header = (
    (text_bytes "RIFF") ++ (put (36 + $data) 4) ++ (text_bytes "WAVEfmt ") ++ (put 16 4) ++ (put 1 2) ++ (put 1 2)
    ++ (put $RATE 4) ++ (put ($RATE * 2) 4) ++ (put 2 2) ++ (put 16 2) ++ (text_bytes "data") ++ (put $data 4)
)
let wav = [(to_binary $bt $header) (to_binary $bt $audio)] | bytes collect
$wav | save -f -r morse.wav
let sum = ($header | math sum) + ($audio | math sum)
print $"Wrote morse.wav: ($wav | bytes length) bytes, checksum ($sum)"
