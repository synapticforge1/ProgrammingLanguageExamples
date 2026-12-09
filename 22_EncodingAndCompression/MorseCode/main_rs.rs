#! rsxtk run $fileName && uv run rsc\play_sounds.py
---
[dependencies]
---
use std::f32::consts::PI;
use std::fs::File;
use std::io::Write;

const E_MS: u32 = 50;
const FREQ: f32 = 1280.0;
const SAMPLE_RATE: u32 = 44100;

fn generate_segment(freq: f32, duration_ms: u32) -> Vec<f32> {
    let num_samples = (SAMPLE_RATE as f32 * (duration_ms as f32 / 1000.0)) as usize;
    let mut samples = Vec::with_capacity(num_samples);
    for t in 0..num_samples {
        samples.push(if freq == 0.0 {
            0.0
        } else {
            (t as f32 * freq * 2.0 * PI / SAMPLE_RATE as f32).sin()
        });
    }
    // Fade-out logic from your working Python script
    let fade_len = (SAMPLE_RATE as f32 * 0.005) as usize;
    if samples.len() > fade_len {
        for i in 0..fade_len {
            let index = samples.len() - 1 - i;
            samples[index] *= i as f32 / fade_len as f32;
        }
    }
    samples
}

fn main() {
    let message = "The red fox chased the black sheep.";
    let mut full_samples = Vec::new();
    println!("Message: {}", message);

    for word in message.to_uppercase().split_whitespace() {
        for c in word.chars() {
            let code = match c {
                'A' => ".-",
                'B' => "-...",
                'C' => "-.-.",
                'D' => "-..",
                'E' => ".",
                'F' => "..-.",
                'G' => "--.",
                'H' => "....",
                'I' => "..",
                'J' => ".---",
                'K' => "-.-",
                'L' => ".-..",
                'M' => "--",
                'N' => "-.",
                'O' => "---",
                'P' => ".--.",
                'Q' => "--.-",
                'R' => ".-.",
                'S' => "...",
                'T' => "-",
                'U' => "..-",
                'V' => "...-",
                'W' => ".--",
                'X' => "-..-",
                'Y' => "-.--",
                'Z' => "--..",
                _ => "",
            };
            print!("{} ", code);
            for symbol in code.chars() {
                full_samples.extend(generate_segment(
                    FREQ,
                    if symbol == '-' { E_MS * 3 } else { E_MS },
                ));
                full_samples.extend(generate_segment(0.0, E_MS));
            }
            full_samples.extend(generate_segment(0.0, E_MS * 2));
        }
        full_samples.extend(generate_segment(0.0, E_MS * 4));
    }

    // Convert and Save PCM data for the Python script to use
    let mut pcm_data = Vec::new();
    for s in full_samples {
        pcm_data.extend_from_slice(&((s.max(-1.0).min(1.0) * 32767.0) as i16).to_le_bytes());
    }
    File::create("rsc\\sound_data.bin")
        .unwrap()
        .write_all(&pcm_data)
        .unwrap();
    println!("\n[WASM logic finished, signal exported]");
}
