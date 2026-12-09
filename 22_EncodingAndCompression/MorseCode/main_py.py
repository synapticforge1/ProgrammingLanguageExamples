# /// script
# dependencies = [
#     "numpy>=2.4.1",
#     "sounddevice>=0.5.5",
# ]
# ///
import numpy as np
import sounddevice as sd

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

def generate_segment(frequency, duration_ms):
    """Generates a sine wave segment with a fade-out to prevent clicking."""
    if frequency == 0:
        return np.zeros(int(SAMPLERATE * duration_ms / 1000))
    
    t = np.linspace(0, duration_ms / 1000, int(SAMPLERATE * duration_ms / 1000), False)
    note = np.sin(frequency * t * 2 * np.pi)
    
    # Apply small fade out to prevent clicking between segments
    fade_len = int(SAMPLERATE * 0.005) # 5ms fade
    if len(note) > fade_len:
        fade_out = np.linspace(1., 0., fade_len)
        note[-fade_len:] *= fade_out
        
    return note

def windows_morse_buffered(text):
    full_audio = []
    print(f"Message: {text}")
    
    for word in text.strip().upper().split(' '):
        for char in word:
            code = CHAR2MORSE.get(char, '?')
            print(f"{code} ", end="", flush=True)
            for element in code:
                if element == '-':
                    # Dah: On for 3E, Off for 1E
                    full_audio.append(generate_segment(FREQ, 3 * E_MS))
                else:
                    # Dit: On for 1E, Off for 1E
                    full_audio.append(generate_segment(FREQ, E_MS))
                
                # Gap between parts of the same letter (1E)
                full_audio.append(generate_segment(0, E_MS))
            
            # Gap between characters (3E total, we already have 1E from above)
            full_audio.append(generate_segment(0, 2 * E_MS))
        
        # Gap between words (7E total)
        full_audio.append(generate_segment(0, 4 * E_MS))
        print("   ", end="")

    print("\nProcessing audio buffer...")
    audio_signal = np.concatenate(full_audio)
    
    # Play the entire pre-built message at once
    sd.play(audio_signal, SAMPLERATE)
    sd.wait()
    print("[Done]")

if __name__ == "__main__":
    msg = "The red fox chased the black sheep."
    windows_morse_buffered(msg)