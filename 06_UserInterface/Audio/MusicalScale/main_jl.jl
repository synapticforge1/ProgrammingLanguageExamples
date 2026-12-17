# Rosetta Code: Musical scale - https://rosettacode.org/wiki/Musical_scale
# Transliterated from main_py.py (the Rosetta Code Julia solution plays the notes through PortAudio; D66 asks for a WAV file instead). Task text: GFDL 1.3. See ATTRIBUTION.md.
using Printf

const FS = 44100
const NOTE_SAMPLES = 22050 # 500 ms
const FADE_LEN = 2205 # 50 ms
names = ["C4", "D4", "E4", "F4", "G4", "A4", "B4", "C5"]
semitones = [0, 2, 4, 5, 7, 9, 11, 12]

le16(v) = UInt8[v & 0xff, (v >> 8) & 0xff]
le32(v) = vcat(le16(v & 0xffff), le16((v >> 16) & 0xffff))

pcm = UInt8[]
for (name, st) in zip(names, semitones)
    freq = 440.0 * 2.0^((st - 9) / 12)
    @printf("%s %.2f\n", name, freq)
    for i in 0:NOTE_SAMPLES-1
        s = sin(freq * (i / FS) * 2 * pi)
        if i >= NOTE_SAMPLES - FADE_LEN
            s *= 1.0 - (i - (NOTE_SAMPLES - FADE_LEN)) / (FADE_LEN - 1)
        end
        append!(pcm, le16(Int(trunc(Int16, s * 32767)) & 0xffff))
    end
end
wav = vcat(codeunits("RIFF"), le32(36 + length(pcm)), codeunits("WAVEfmt "), le32(16),
           le16(1), le16(1), le32(FS), le32(FS * 2), le16(2), le16(16),
           codeunits("data"), le32(length(pcm)), pcm)

dir = get(ENV, "EXAMPLE_BUILD_DIR", "")
if !isempty(dir)
    write(joinpath(dir, "scale.wav"), wav)
end
println("Samples: ", length(pcm) ÷ 2)
println("WAV bytes: ", length(wav))
