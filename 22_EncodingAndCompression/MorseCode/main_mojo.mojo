# Rosetta Code: Morse code - https://rosettacode.org/wiki/Morse_code
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# Changed (D32): writes morse.wav (integer samples, no numpy or sounddevice) and prints the codes and a checksum instead of playing the sound.

comptime E_MS = 50
comptime FREQ = 1280
comptime SAMPLERATE = 44100
comptime AMPLITUDE_SCALE = 2


def char2morse() -> Dict[String, String]:
    return {
        "!": "---.", "\"": ".-..-.", "$": "...-..-", "'": ".----.",
        "(": "-.--.", ")": "-.--.-", "+": ".-.-.", ",": "--..--",
        "-": "-....-", ".": ".-.-.-", "/": "-..-.",
        "0": "-----", "1": ".----", "2": "..---", "3": "...--",
        "4": "....-", "5": ".....", "6": "-....", "7": "--...",
        "8": "---..", "9": "----.",
        ":": "---...", ";": "-.-.-.", "=": "-...-", "?": "..--..",
        "@": ".--.-.",
        "A": ".-", "B": "-...", "C": "-.-.", "D": "-..",
        "E": ".", "F": "..-.", "G": "--.", "H": "....",
        "I": "..", "J": ".---", "K": "-.-", "L": ".-..",
        "M": "--", "N": "-.", "O": "---", "P": ".--.",
        "Q": "--.-", "R": ".-.", "S": "...", "T": "-",
        "U": "..-", "V": "...-", "W": ".--", "X": "-..-",
        "Y": "-.--", "Z": "--..",
        "[": "-.--.", "]": "-.--.-", "_": "..--.-",
    }


def generate_segment(mut audio: List[Int], frequency: Int, duration_ms: Int):
    """Integer-only samples (a triangle wave, so every language writes the same bytes)."""
    var count = SAMPLERATE * duration_ms // 1000
    for i in range(count):
        if frequency == 0:
            audio.append(0)
            continue
        var p = i * frequency % SAMPLERATE
        var q: Int
        if p < 11025:
            q = p
        elif p < 33075:
            q = 22050 - p
        else:
            q = p - SAMPLERATE
        audio.append(AMPLITUDE_SCALE * q)


def put_u32(mut b: List[UInt8], v: Int):
    for k in range(4):
        b.append(UInt8((v >> (8 * k)) & 255))


def put_u16(mut b: List[UInt8], v: Int):
    for k in range(2):
        b.append(UInt8((v >> (8 * k)) & 255))


def main() raises:
    var text = "The red fox chased the black sheep."
    var audio = List[Int]()
    var CHAR2MORSE = char2morse()
    print("Message: " + text)
    var line = String()
    for word in String(text.strip().upper()).split(" "):
        for ch in word.codepoint_slices():
            var code = CHAR2MORSE.get(String(ch), "?")
            line += code + " "
            for element in code.as_bytes():
                if element == UInt8(ord("-")):
                    generate_segment(audio, FREQ, 3 * E_MS)
                else:
                    generate_segment(audio, FREQ, E_MS)
                generate_segment(audio, 0, E_MS)
            generate_segment(audio, 0, 2 * E_MS)
        generate_segment(audio, 0, 4 * E_MS)
        line += "   "
    print(line)

    # RIFF/WAVE, PCM, 16-bit mono, written next to this script
    var n = len(audio) * 2
    var wav = List[UInt8]()
    for c in "RIFF".as_bytes():
        wav.append(c)
    put_u32(wav, 36 + n)
    for c in "WAVEfmt ".as_bytes():
        wav.append(c)
    put_u32(wav, 16)
    put_u16(wav, 1)
    put_u16(wav, 1)
    put_u32(wav, SAMPLERATE)
    put_u32(wav, SAMPLERATE * 2)
    put_u16(wav, 2)
    put_u16(wav, 16)
    for c in "data".as_bytes():
        wav.append(c)
    put_u32(wav, n)
    for s in audio:
        put_u16(wav, s & 0xFFFF)
    with open("morse.wav", "w") as f:
        f.write_bytes(wav)
    var total = 0
    for b in wav:
        total += Int(b)
    print("Wrote morse.wav:", len(wav), "bytes, checksum", total % 4294967296)
