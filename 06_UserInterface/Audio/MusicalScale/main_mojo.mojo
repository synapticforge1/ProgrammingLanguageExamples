# Rosetta Code: Musical scale - https://rosettacode.org/wiki/Musical_scale
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# Changed (D66): writes the scale to scale.wav in EXAMPLE_BUILD_DIR instead of playing it. The 44-byte WAV header is
#   written by hand as bytes (as main_rs.rs does), and the frequencies are printed with 2 decimals by a small helper
#   because Mojo has no float format spec.
from std.math import sin, pi
from std.os import getenv

comptime fs = 44100


def push_u16(mut out: List[UInt8], v: Int):
    out.append(UInt8(v & 255))
    out.append(UInt8((v >> 8) & 255))


def push_u32(mut out: List[UInt8], v: Int):
    push_u16(out, v & 65535)
    push_u16(out, (v >> 16) & 65535)


def push_str(mut out: List[UInt8], s: String):
    for b in s.as_bytes():
        out.append(b)


def two_decimals(x: Float64) -> String:
    var cents = Int(round(x * 100.0))
    var frac = cents % 100
    return String(cents // 100) + "." + ("0" if frac < 10 else "") + String(frac)


def main() raises:
    var names: List[String] = ["C4", "D4", "E4", "F4", "G4", "A4", "B4", "C5"]
    var semitones: List[Int] = [0, 2, 4, 5, 7, 9, 11, 12]
    var notes = List[Float64]()
    for s in semitones:
        notes.append(440.0 * 2.0 ** (Float64(s - 9) / 12.0))
    for i in range(len(names)):
        print(names[i], two_decimals(notes[i]))

    var fade_len = Int(Float64(fs) * 0.05)
    var n = Int(Float64(fs) * 500.0 / 1000.0)
    var pcm = List[UInt8]()
    var count = 0
    for freq in notes:
        var note = List[Float64]()
        for i in range(n):
            note.append(sin(freq * (Float64(i) / Float64(fs)) * 2.0 * pi))
        for j in range(fade_len):
            note[n - fade_len + j] *= 1.0 - Float64(j) / Float64(fade_len - 1)
        for s in note:
            var v = Int(s * 32767.0)
            push_u16(pcm, v & 65535)
        count += len(note)

    var wav = List[UInt8]()
    push_str(wav, "RIFF")
    push_u32(wav, 36 + len(pcm))
    push_str(wav, "WAVEfmt ")
    push_u32(wav, 16)
    push_u16(wav, 1)
    push_u16(wav, 1)
    push_u32(wav, fs)
    push_u32(wav, fs * 2)
    push_u16(wav, 2)
    push_u16(wav, 16)
    push_str(wav, "data")
    push_u32(wav, len(pcm))
    wav.extend(pcm.copy())

    var build_dir = getenv("EXAMPLE_BUILD_DIR")
    if build_dir.byte_length() > 0:
        with open(build_dir + "/scale.wav", "w") as f:
            f.write_bytes(wav)
    print("Samples:", count)
    print("WAV bytes:", len(wav))
