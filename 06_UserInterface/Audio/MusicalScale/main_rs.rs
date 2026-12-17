#! rsxtk run $fileName
---
[dependencies]
---
// Rosetta Code: Musical scale - https://rosettacode.org/wiki/Musical_scale
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D66): writes the scale to scale.wav in EXAMPLE_BUILD_DIR (a complete WAV file) instead of rsc/sound_data.bin for
//   rsc/play_sounds.py, uses the equal-temperament frequencies from A4 = 440 Hz (f64), and prints each note, the sample count and the WAV size.
use std::f64::consts::PI;
use std::fs::File;
use std::io::Write;

const SAMPLE_RATE: u32 = 44100;

fn generate_melody_samples(frequencies: &[f64], duration_ms: u32) -> Vec<f64> {
    let mut full_audio = Vec::new();

    // 50ms fade length to match your Python int(fs * 0.05)
    let fade_len = (SAMPLE_RATE as f64 * 0.05) as usize;

    for &freq in frequencies {
        let num_samples = (SAMPLE_RATE as f64 * (duration_ms as f64 / 1000.0)) as usize;
        let mut note = Vec::with_capacity(num_samples);

        for i in 0..num_samples {
            let t = i as f64 / SAMPLE_RATE as f64;
            note.push((freq * t * 2.0 * PI).sin());
        }

        // Apply fade-out to the end of the note to keep it crisp
        if note.len() > fade_len {
            for i in 0..fade_len {
                let index = note.len() - 1 - i;
                let fade_factor = i as f64 / (fade_len - 1) as f64;
                note[index] *= fade_factor;
            }
        }
        full_audio.extend(note);
    }
    full_audio
}

fn main() {
    // C4 to C5 scale, equal temperament from A4 = 440 Hz
    let names = ["C4", "D4", "E4", "F4", "G4", "A4", "B4", "C5"];
    let semitones = [0, 2, 4, 5, 7, 9, 11, 12];
    let notes: Vec<f64> = semitones.iter().map(|&s| 440.0 * 2f64.powf((s - 9) as f64 / 12.0)).collect();
    for (name, freq) in names.iter().zip(&notes) {
        println!("{} {:.2}", name, freq);
    }
    let samples = generate_melody_samples(&notes, 500);

    // Convert F64 to I16 PCM
    let mut pcm_data = Vec::new();
    for s in &samples {
        let clamped = s.max(-1.0).min(1.0);
        pcm_data.extend_from_slice(&((clamped * 32767.0) as i16).to_le_bytes());
    }

    // WAV header: 16-bit mono PCM
    let mut wav = Vec::new();
    wav.extend_from_slice(b"RIFF");
    wav.extend_from_slice(&(36 + pcm_data.len() as u32).to_le_bytes());
    wav.extend_from_slice(b"WAVEfmt ");
    wav.extend_from_slice(&16u32.to_le_bytes());
    wav.extend_from_slice(&1u16.to_le_bytes());
    wav.extend_from_slice(&1u16.to_le_bytes());
    wav.extend_from_slice(&SAMPLE_RATE.to_le_bytes());
    wav.extend_from_slice(&(SAMPLE_RATE * 2).to_le_bytes());
    wav.extend_from_slice(&2u16.to_le_bytes());
    wav.extend_from_slice(&16u16.to_le_bytes());
    wav.extend_from_slice(b"data");
    wav.extend_from_slice(&(pcm_data.len() as u32).to_le_bytes());
    wav.extend_from_slice(&pcm_data);

    if let Ok(dir) = std::env::var("EXAMPLE_BUILD_DIR") {
        if !dir.is_empty() {
            let mut file = File::create(format!("{}/scale.wav", dir)).expect("Failed to create file");
            file.write_all(&wav).expect("Failed to write data");
        }
    }
    println!("Samples: {}", samples.len());
    println!("WAV bytes: {}", wav.len());
}
