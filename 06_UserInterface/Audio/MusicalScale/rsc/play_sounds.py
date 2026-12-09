# /// script
# dependencies = [
#     "numpy>=2.4.1",
#     "sounddevice>=0.5.5",
# ]
# ///
import numpy as np
import sounddevice as sd
import os
import sys

def play_exported_morse():
    # Get the directory where THIS script is located
    script_dir = os.path.dirname(os.path.abspath(__file__))
    # Construct the path to the bin file in the same folder
    file_path = os.path.join(script_dir, "sound_data.bin")
    
    fs = 44100
    
    if not os.path.exists(file_path):
        print(f"Error: Could not find {file_path}")
        return

    # Read the raw 16-bit PCM data from Rust
    try:
        raw_data = np.fromfile(file_path, dtype=np.int16)
        
        # Convert back to float32 (-1.0 to 1.0)
        audio_signal = raw_data.astype(np.float32) / 32767.0
        
        print(f"Playing {len(audio_signal)} samples from {file_path}...")
        sd.play(audio_signal, fs)
        sd.wait()
        print("Playback complete.")
        
    except Exception as e:
        print(f"An error occurred during playback: {e}")

if __name__ == "__main__":
    play_exported_morse()