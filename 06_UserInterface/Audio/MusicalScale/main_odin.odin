// Rosetta Code: Musical scale - https://rosettacode.org/wiki/Musical_scale
// Transliterated from main_py.py (the Rosetta Code Odin solution plays the notes through miniaudio; D66 asks for a WAV file instead). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"
import "core:math"
import "core:os"
import "core:strings"

FS :: 44100
NOTE_SAMPLES :: 22050 // 500 ms
FADE_LEN :: 2205 // 50 ms

put16 :: proc(b: []u8, at: int, v: u32) {
	b[at] = u8(v & 255)
	b[at + 1] = u8((v >> 8) & 255)
}

put32 :: proc(b: []u8, at: int, v: u32) {
	put16(b, at, v & 65535)
	put16(b, at + 2, (v >> 16) & 65535)
}

put_tag :: proc(b: []u8, at: int, t: string) {
	for i in 0 ..< 4 {
		b[at + i] = t[i]
	}
}

main :: proc() {
	names := [8]string{"C4", "D4", "E4", "F4", "G4", "A4", "B4", "C5"}
	semitones := [8]int{0, 2, 4, 5, 7, 9, 11, 12}
	total :: 8 * NOTE_SAMPLES
	data_len := u32(total * 2)
	wav := make([]u8, 44 + int(data_len))
	defer delete(wav)

	put_tag(wav, 0, "RIFF"); put32(wav, 4, 36 + data_len)
	put_tag(wav, 8, "WAVE"); put_tag(wav, 12, "fmt "); put32(wav, 16, 16)
	put16(wav, 20, 1); put16(wav, 22, 1) // PCM, mono
	put32(wav, 24, FS); put32(wav, 28, FS * 2)
	put16(wav, 32, 2); put16(wav, 34, 16)
	put_tag(wav, 36, "data"); put32(wav, 40, data_len)

	for k in 0 ..< 8 {
		freq := 440.0 * math.pow(2.0, f64(semitones[k] - 9) / 12.0)
		fmt.printfln("%s %.2f", names[k], freq)
		for i in 0 ..< NOTE_SAMPLES {
			s := math.sin(freq * (f64(i) / FS) * 2 * math.PI)
			if i >= NOTE_SAMPLES - FADE_LEN {
				s *= 1.0 - f64(i - (NOTE_SAMPLES - FADE_LEN)) / f64(FADE_LEN - 1)
			}
			v := i16(s * 32767)
			put16(wav, 44 + (k * NOTE_SAMPLES + i) * 2, u32(u16(v)))
		}
	}

	dir := os.get_env("EXAMPLE_BUILD_DIR", context.allocator)
	defer delete(dir)
	if dir != "" {
		path := strings.concatenate({dir, "/scale.wav"})
		defer delete(path)
		_ = os.write_entire_file(path, wav)
	}
	fmt.printfln("Samples: %d", total)
	fmt.printfln("WAV bytes: %d", len(wav))
}
