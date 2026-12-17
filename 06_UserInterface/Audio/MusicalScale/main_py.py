# Rosetta Code: Musical scale - https://rosettacode.org/wiki/Musical_scale
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Changed (D66): writes the scale to scale.wav in EXAMPLE_BUILD_DIR (standard library wave module) instead of playing it
#   with numpy and sounddevice, uses the equal-temperament frequencies from A4 = 440 Hz, and prints each note, the sample count and the WAV size.
import math
import os
import struct
import wave

def write_melody(path, frequencies, duration_ms):
    fs = 44100
    full_audio = []

    # Create a small "fade out" for each note to prevent clicking
    fade_len = int(fs * 0.05)
    fade_out = [1.0 - j / (fade_len - 1) for j in range(fade_len)]

    for freq in frequencies:
        n = int(fs * duration_ms / 1000)
        note = [math.sin(freq * (i / fs) * 2 * math.pi) for i in range(n)]

        # Apply fade to the end of the note to keep it crisp
        for j in range(fade_len):
            note[n - fade_len + j] *= fade_out[j]
        full_audio.extend(note)

    pcm = struct.pack("<%dh" % len(full_audio), *[int(s * 32767) for s in full_audio])
    if path:
        with wave.open(path, "wb") as w:
            w.setnchannels(1)
            w.setsampwidth(2)
            w.setframerate(fs)
            w.writeframes(pcm)
    return len(full_audio), 44 + len(pcm)

names = ["C4", "D4", "E4", "F4", "G4", "A4", "B4", "C5"]
semitones = [0, 2, 4, 5, 7, 9, 11, 12]
notes = [440.0 * 2 ** ((s - 9) / 12) for s in semitones]
for name, freq in zip(names, notes):
    print(f"{name} {freq:.2f}")
build_dir = os.environ.get("EXAMPLE_BUILD_DIR")
path = os.path.join(build_dir, "scale.wav") if build_dir else None
samples, size = write_melody(path, notes, 500)
print(f"Samples: {samples}")
print(f"WAV bytes: {size}")
