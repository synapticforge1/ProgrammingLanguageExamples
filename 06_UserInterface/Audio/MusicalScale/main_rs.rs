#! rsxtk run $fileName && uv run rsc/play_sounds.py
---
[dependencies]
---
use std::f32::consts::PI;
use std::fs::File;
use std::io::Write;

const SAMPLE_RATE: u32 = 44100;

fn generate_melody_samples(frequencies: &[f32], duration_ms: u32) -> Vec<f32> {
    let mut full_audio = Vec::new();
    
    // 50ms fade length to match your Python int(fs * 0.05)
    let fade_len = (SAMPLE_RATE as f32 * 0.05) as usize;

    for &freq in frequencies {
        let num_samples = (SAMPLE_RATE as f32 * (duration_ms as f32 / 1000.0)) as usize;
        let mut note = Vec::with_capacity(num_samples);

        for i in 0..num_samples {
            let t = i as f32 / SAMPLE_RATE as f32;
            note.push((freq * t * 2.0 * PI).sin());
        }

        // Apply fade-out to the end of the note to keep it crisp
        if note.len() > fade_len {
            for i in 0..fade_len {
                let index = note.len() - 1 - i;
                let fade_factor = i as f32 / fade_len as f32;
                note[index] *= fade_factor;
            }
        }
        full_audio.extend(note);
    }
    full_audio
}

fn main() {
    // C4 to C5 scale matching your Python list
    let notes = [261.63, 293.66, 329.63, 349.23, 392.00, 440.00, 493.88, 523.25];
    let samples = generate_melody_samples(&notes, 500);

    // Convert F32 to I16 PCM for the binary export
    let mut pcm_data = Vec::new();
    for s in samples {
        let clamped = s.max(-1.0).min(1.0);
        pcm_data.extend_from_slice(&((clamped * 32767.0) as i16).to_le_bytes());
    }

    // Export to the rsc folder for the Python consumer
    let mut file = File::create("rsc/sound_data.bin").expect("Failed to create file");
    file.write_all(&pcm_data).expect("Failed to write data");
    
    println!("Melody generated and exported to rsc/sound_data.bin");
}