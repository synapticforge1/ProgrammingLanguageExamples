// Rosetta Code: One-time pad - https://rosettacode.org/wiki/One-time_pad
// Based on the Rosetta Code V (Vlang) solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
import os

const pad_name = 'rsc/pad.1tp' // the task's Wikipedia example pad (never changed)
const copy_name = 'otp_demo.1tp' // temporary working copy, deleted at the end
const message = 'SEND MORE MONEY TO THE OLD MILL AT NOON'

fn letter_val(c u8) int {
	return int(c - `A`)
}

// keep only the letters A-Z (whitespace and the '-' used mark are ignored)
fn letters(s string) string {
	return s.to_upper().bytes().filter(it >= `A` && it <= `Z`).bytestr()
}

// apply pad letters to text letters: mode +1 encrypts, -1 decrypts
fn apply_pad(text string, pad string, mode int) string {
	mut out := []u8{cap: text.len}
	for i, c in text.bytes() {
		k := letter_val(pad[i])
		v := (letter_val(c) + mode * k) % 26
		out << u8((v + 26) % 26 + int(`A`))
	}
	return out.bytestr()
}

fn read_lines(name string) []string {
	return os.read_file(name) or { '' }.trim_right('\n').split('\n')
}

fn write_lines(name string, lines []string) {
	os.write_file(name, lines.join('\n') + '\n') or { panic(err) }
}

fn main() {
	os.cp(pad_name, copy_name) or { panic(err) }
	mut lines := read_lines(copy_name)
	mut used := 0
	for l in lines {
		if l.starts_with('-') {
			used++
		}
	}
	println('Pad copy ${copy_name}: ${lines.len} lines, ${used} used')

	plain := letters(message)
	println('Message    : ${message}')
	println('Plaintext  : ${plain}')

	// use the next unused pad line: find its index and mark it used with '-'
	mut idx := 0
	for i, l in lines {
		if l.starts_with(' ') {
			idx = i
			break
		}
	}
	mut key := letters(lines[idx])[..plain.len]
	lines[idx] = '-' + lines[idx][1..]
	println('Pad line   : ${idx + 1}')
	println('Key letters: ${key}')
	cipher := apply_pad(plain, key, 1)
	println('Ciphertext : ${cipher}')
	write_lines(copy_name, lines)

	println('Pad copy after encryption:')
	for line in read_lines(copy_name) {
		println(line.trim_right(' '))
	}

	// The receiver's side: the same pad line, now marked used, decrypts the message.
	lines = read_lines(copy_name)
	key = letters(lines[idx])[..cipher.len]
	println('Decrypted  : ${apply_pad(cipher, key, -1)}')

	os.rm(copy_name) or { panic(err) }
	println('Pad copy deleted.')
}
