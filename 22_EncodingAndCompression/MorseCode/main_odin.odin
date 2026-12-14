// Rosetta Code: Morse code - https://rosettacode.org/wiki/Morse_code
// Transliterated from main_go.go (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"
import "core:os"
import "core:strings"

E_MS :: 50 // element time in ms
FREQ :: 1280 // tone frequency in Hz
RATE :: 44100

ASCII :: "!\"$'()+,-./0123456789:;=?@ABCDEFGHIJKLMNOPQRSTUVWXYZ[]_"
ITU := [?]string{
	"---.", ".-..-.", "...-..-", ".----.", "-.--.", "-.--.-", ".-.-.", "--..--", "-....-", ".-.-.-", "-..-.",
	"-----", ".----", "..---", "...--", "....-", ".....", "-....", "--...", "---..", "----.",
	"---...", "-.-.-.", "-...-", "..--..", ".--.-.",
	".-", "-...", "-.-.", "-..", ".", "..-.", "--.", "....", "..", ".---", "-.-", ".-..", "--",
	"-.", "---", ".--.", "--.-", ".-.", "...", "-", "..-", "...-", ".--", "-..-", "-.--", "--..",
	"-.--.", "-.--.-", "..--.-",
}

audio: [700000]i16
n_audio := 0
wav: [44 + 1400000]u8
pos := 0

// Integer-only samples (a triangle wave) so every language writes the same bytes.
segment :: proc(freq: int, duration_ms: int) {
	count := RATE * duration_ms / 1000
	for i in 0 ..< count {
		s := 0
		if freq != 0 {
			p := i * freq % RATE
			q := p - RATE
			if p < 11025 {
				q = p
			} else if p < 33075 {
				q = 22050 - p
			}
			s = 2 * q
		}
		audio[n_audio] = i16(s)
		n_audio += 1
	}
}

put :: proc(v: int, bytes: int) {
	for i in 0 ..< bytes {
		wav[pos] = u8((v >> uint(8 * i)) & 255)
		pos += 1
	}
}

put_str :: proc(s: string) {
	for c in transmute([]u8)s {
		wav[pos] = c
		pos += 1
	}
}

main :: proc() {
	message := "The red fox chased the black sheep."
	fmt.printf("Message: %s\n", message)
	for i in 0 ..= len(message) {
		c: u8 = ' '
		if i < len(message) {
			c = message[i]
		}
		if c >= 'a' && c <= 'z' {
			c -= 32
		}
		if c == ' ' {
			segment(0, 4 * E_MS) // gap between words (7E in all)
			fmt.print("   ")
			continue
		}
		code := "?"
		if x := strings.index_byte(ASCII, c); x >= 0 {
			code = ITU[x]
		}
		fmt.printf("%s ", code)
		for m in transmute([]u8)code {
			segment(FREQ, m == '-' ? 3 * E_MS : E_MS)
			segment(0, E_MS) // gap inside a letter (1E)
		}
		segment(0, 2 * E_MS) // gap between letters (3E in all)
	}
	fmt.println()

	// RIFF/WAVE, PCM, 16-bit mono
	data := n_audio * 2
	put_str("RIFF")
	put(36 + data, 4)
	put_str("WAVEfmt ")
	put(16, 4); put(1, 2); put(1, 2); put(RATE, 4); put(RATE * 2, 4); put(2, 2); put(16, 2)
	put_str("data")
	put(data, 4)
	for i in 0 ..< n_audio {
		put(int(u16(audio[i])), 2)
	}
	sum := 0
	for i in 0 ..< pos {
		sum += int(wav[i])
	}
	if os.write_entire_file("morse.wav", wav[:pos]) != nil {
		os.exit(1)
	}
	fmt.printf("Wrote morse.wav: %d bytes, checksum %d\n", pos, sum)
}
