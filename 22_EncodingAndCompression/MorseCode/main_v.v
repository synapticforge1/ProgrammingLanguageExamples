// Rosetta Code: Morse code - https://rosettacode.org/wiki/Morse_code
// Based on the Rosetta Code V solution (GFDL 1.3), adapted to the shared test data: it keeps the const table of [char, code] pairs and the loop over the text, but writes morse.wav (D32). See ATTRIBUTION.md.
import os

const e_ms = 50 // element time in ms
const freq = 1280 // tone frequency in Hz
const rate = 44100

const morse_code = [['!', '---.'], ['"', '.-..-.'], ['$', '...-..-'], ["'", '.----.'], ['(', '-.--.'], [')', '-.--.-'],
	['+', '.-.-.'], [',', '--..--'], ['-', '-....-'], ['.', '.-.-.-'], ['/', '-..-.'],
	['0', '-----'], ['1', '.----'], ['2', '..---'], ['3', '...--'], ['4', '....-'],
	['5', '.....'], ['6', '-....'], ['7', '--...'], ['8', '---..'], ['9', '----.'],
	[':', '---...'], [';', '-.-.-.'], ['=', '-...-'], ['?', '..--..'], ['@', '.--.-.'],
	['A', '.-'], ['B', '-...'], ['C', '-.-.'], ['D', '-..'], ['E', '.'], ['F', '..-.'],
	['G', '--.'], ['H', '....'], ['I', '..'], ['J', '.---'], ['K', '-.-'], ['L', '.-..'],
	['M', '--'], ['N', '-.'], ['O', '---'], ['P', '.--.'], ['Q', '--.-'], ['R', '.-.'],
	['S', '...'], ['T', '-'], ['U', '..-'], ['V', '...-'], ['W', '.--'], ['X', '-..-'],
	['Y', '-.--'], ['Z', '--..'], ['[', '-.--.'], [']', '-.--.-'], ['_', '..--.-']]

// Integer-only samples (a triangle wave) so every language writes the same bytes.
fn segment(mut audio []i16, frequency int, duration_ms int) {
	count := rate * duration_ms / 1000
	for i in 0 .. count {
		mut s := 0
		if frequency != 0 {
			p := i * frequency % rate
			q := if p < 11025 { p } else if p < 33075 { 22050 - p } else { p - rate }
			s = 2 * q
		}
		audio << i16(s)
	}
}

fn put(mut wav []u8, v u32, bytes int) {
	for i in 0 .. bytes {
		wav << u8((v >> u32(8 * i)) & 255)
	}
}

fn main() {
	message := 'The red fox chased the black sheep.'
	println('Message: ${message}')
	mut audio := []i16{}
	mut shown := ''
	for word in message.trim_space().to_upper().split(' ') {
		for ch in word {
			mut code := '?'
			for pair in morse_code {
				if pair[0][0] == ch {
					code = pair[1]
				}
			}
			shown += code + ' '
			for element in code {
				segment(mut audio, freq, if element == `-` { 3 * e_ms } else { e_ms })
				segment(mut audio, 0, e_ms) // gap inside a letter (1E)
			}
			segment(mut audio, 0, 2 * e_ms) // gap between letters (3E in all)
		}
		segment(mut audio, 0, 4 * e_ms) // gap between words (7E in all)
		shown += '   '
	}
	println(shown)

	// RIFF/WAVE, PCM, 16-bit mono
	data := u32(audio.len * 2)
	mut wav := []u8{}
	wav << 'RIFF'.bytes()
	put(mut wav, 36 + data, 4)
	wav << 'WAVEfmt '.bytes()
	put(mut wav, 16, 4)
	put(mut wav, 1, 2)
	put(mut wav, 1, 2)
	put(mut wav, rate, 4)
	put(mut wav, rate * 2, 4)
	put(mut wav, 2, 2)
	put(mut wav, 16, 2)
	wav << 'data'.bytes()
	put(mut wav, data, 4)
	for s in audio {
		put(mut wav, u32(u16(s)), 2)
	}
	mut sum := u32(0)
	for b in wav {
		sum += b
	}
	os.write_file_array('morse.wav', wav) or { panic(err) }
	println('Wrote morse.wav: ${wav.len} bytes, checksum ${sum}')
}
