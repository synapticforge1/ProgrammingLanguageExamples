# /// script
# dependencies = [
#     "numpy>=2.4.1",
#     "sounddevice>=0.5.5",
# ]
# ///
import numpy as np
import sounddevice as sd

def play_melody(frequencies, duration_ms):
    fs = 44100
    full_audio = []
    
    # Create a small "fade out" for each note to prevent clicking
    fade_len = int(fs * 0.05) 
    fade_out = np.linspace(1., 0., fade_len)

    for freq in frequencies:
        t = np.linspace(0, duration_ms/1000, int(fs * duration_ms/1000), False)
        note = np.sin(freq * t * 2 * np.pi)
        
        # Apply fade to the end of the note to keep it crisp
        note[-fade_len:] *= fade_out
        full_audio.append(note)

    # Concatenate all notes into one long array
    audio_signal = np.concatenate(full_audio)
    
    # Play the entire sequence at once
    sd.play(audio_signal, fs)
    sd.wait()

notes = [261.63, 293.66, 329.63, 349.23, 392.00, 440.00, 493.88, 523.25]
play_melody(notes, 500)