# Rosetta Code: Musical scale - https://rosettacode.org/wiki/Musical_scale
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const FS = 44100
const NOTE_SAMPLES = 22050 # 500 ms
const FADE_LEN = 2205 # 50 ms
const PI = 3.141592653589793

def le16 [v: int] { $v | into binary | bytes at 0..1 }
def le32 [v: int] { $v | into binary | bytes at 0..3 }

let names = [C4 D4 E4 F4 G4 A4 B4 C5]
let semitones = [0 2 4 5 7 9 11 12]

mut parts = []
for k in 0..<8 {
    let freq = 440.0 * (2.0 ** ((($semitones | get $k) - 9) / 12.0))
    print $"($names | get $k) ($freq | math round --precision 2 | into string --decimals 2)"
    let note = 0..<$NOTE_SAMPLES | each {|i|
        mut s = ($freq * ($i / $FS) * 2 * $PI | math sin)
        if $i >= ($NOTE_SAMPLES - $FADE_LEN) {
            $s = $s * (1.0 - ($i - ($NOTE_SAMPLES - $FADE_LEN)) / ($FADE_LEN - 1))
        }
        le16 (($s * 32767) | into int)
    }
    $parts = ($parts | append $note)
}
let pcm = ($parts | flatten | bytes collect)
let data_len = ($pcm | bytes length)
let wav = [
    ("RIFF" | into binary) (le32 (36 + $data_len)) ("WAVEfmt " | into binary) (le32 16)
    (le16 1) (le16 1) (le32 $FS) (le32 ($FS * 2)) (le16 2) (le16 16)
    ("data" | into binary) (le32 $data_len) $pcm
] | bytes collect

let dir = ($env.EXAMPLE_BUILD_DIR? | default "")
if $dir != "" {
    $wav | save --raw --force $"($dir)/scale.wav"
}
print $"Samples: ($data_len // 2)"
print $"WAV bytes: ($wav | bytes length)"
