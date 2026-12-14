# Rosetta Code: Morse code - https://rosettacode.org/wiki/Morse_code
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Changed (D32): writes morse.wav (integer samples, no numpy or sounddevice) and prints the codes and a checksum instead of playing the sound.
import os
import struct

# Morse Code Dictionary
CHAR2MORSE = {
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

# Timing and Frequency Constants
E_MS = 50      # Element time in ms
FREQ = 1280    # Tone freq in Hz
SAMPLERATE = 44100
AMPLITUDE_SCALE = 2   # triangle wave peak is 11025, so samples peak at 22050

def generate_segment(frequency, duration_ms):
    """Integer-only samples (a triangle wave, so every language writes the same bytes)."""
    count = SAMPLERATE * duration_ms // 1000
    if frequency == 0:
        return [0] * count
    note = []
    for i in range(count):
        p = i * frequency % SAMPLERATE          # phase, 0..SAMPLERATE-1
        if p < 11025:
            q = p
        elif p < 33075:
            q = 22050 - p
        else:
            q = p - SAMPLERATE
        note.append(AMPLITUDE_SCALE * q)
    return note

def windows_morse_buffered(text):
    full_audio = []
    print(f"Message: {text}")
    
    for word in text.strip().upper().split(' '):
        for char in word:
            code = CHAR2MORSE.get(char, '?')
            print(f"{code} ", end="")
            for element in code:
                if element == '-':
                    # Dah: On for 3E, Off for 1E
                    full_audio += generate_segment(FREQ, 3 * E_MS)
                else:
                    # Dit: On for 1E, Off for 1E
                    full_audio += generate_segment(FREQ, E_MS)
                
                # Gap between parts of the same letter (1E)
                full_audio += generate_segment(0, E_MS)
            
            # Gap between characters (3E total, we already have 1E from above)
            full_audio += generate_segment(0, 2 * E_MS)
        
        # Gap between words (7E total)
        full_audio += generate_segment(0, 4 * E_MS)
        print("   ", end="")
    print()

    # RIFF/WAVE, PCM, 16-bit mono, written next to this script
    data = struct.pack(f"<{len(full_audio)}h", *full_audio)
    header = struct.pack("<4sI4s4sIHHIIHH4sI", b"RIFF", 36 + len(data), b"WAVE", b"fmt ", 16, 1, 1,
                         SAMPLERATE, SAMPLERATE * 2, 2, 16, b"data", len(data))
    wav = header + data
    with open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "morse.wav"), "wb") as f:
        f.write(wav)
    print(f"Wrote morse.wav: {len(wav)} bytes, checksum {sum(wav) % 2**32}")

if __name__ == "__main__":
    msg = "The red fox chased the black sheep."
    windows_morse_buffered(msg)
