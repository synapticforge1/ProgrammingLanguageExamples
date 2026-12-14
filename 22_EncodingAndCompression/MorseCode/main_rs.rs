---
[dependencies]
---
// Rosetta Code: Morse code - https://rosettacode.org/wiki/Morse_code
// Existing Rust version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D32): writes morse.wav (integer samples, no sound is played) and prints the codes and a checksum.
use std::fs::File;
use std::io::Write;

const E_MS: u32 = 50;
const FREQ: u32 = 1280;
const SAMPLE_RATE: u32 = 44100;

fn generate_segment(freq: u32, duration_ms: u32) -> Vec<i16> {
    let num_samples = (SAMPLE_RATE * duration_ms / 1000) as usize;
    let mut samples = Vec::with_capacity(num_samples);
    for t in 0..num_samples as u32 {
        // integer-only triangle wave, so every language writes the same bytes
        samples.push(if freq == 0 {
            0
        } else {
            let p = t * freq % SAMPLE_RATE;
            let q = if p < 11025 { p as i32 } else if p < 33075 { 22050 - p as i32 } else { p as i32 - SAMPLE_RATE as i32 };
            (2 * q) as i16
        });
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
                '.' => ".-.-.-",
                _ => "",
            };
            print!("{} ", code);
            for symbol in code.chars() {
                full_samples.extend(generate_segment(
                    FREQ,
                    if symbol == '-' { E_MS * 3 } else { E_MS },
                ));
                full_samples.extend(generate_segment(0, E_MS));
            }
            full_samples.extend(generate_segment(0, E_MS * 2));
        }
        full_samples.extend(generate_segment(0, E_MS * 4));
        print!("   ");
    }
    println!();

    // RIFF/WAVE, PCM, 16-bit mono, written into the folder
    let data_len = full_samples.len() as u32 * 2;
    let mut wav = Vec::new();
    wav.extend_from_slice(b"RIFF");
    wav.extend_from_slice(&(36 + data_len).to_le_bytes());
    wav.extend_from_slice(b"WAVEfmt ");
    wav.extend_from_slice(&16u32.to_le_bytes());
    wav.extend_from_slice(&1u16.to_le_bytes());
    wav.extend_from_slice(&1u16.to_le_bytes());
    wav.extend_from_slice(&SAMPLE_RATE.to_le_bytes());
    wav.extend_from_slice(&(SAMPLE_RATE * 2).to_le_bytes());
    wav.extend_from_slice(&2u16.to_le_bytes());
    wav.extend_from_slice(&16u16.to_le_bytes());
    wav.extend_from_slice(b"data");
    wav.extend_from_slice(&data_len.to_le_bytes());
    for s in full_samples {
        wav.extend_from_slice(&s.to_le_bytes());
    }
    File::create("morse.wav").unwrap().write_all(&wav).unwrap();
    let sum = wav.iter().fold(0u32, |a, &b| a + b as u32);
    println!("Wrote morse.wav: {} bytes, checksum {}", wav.len(), sum);
}
