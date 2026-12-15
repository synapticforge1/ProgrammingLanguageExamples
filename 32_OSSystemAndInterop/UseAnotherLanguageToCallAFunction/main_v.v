// Rosetta Code: Use another language to call a function - https://rosettacode.org/wiki/Use_another_language_to_call_a_function
// Transliterated from main_c.c (Rosetta Code has no V solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// D37: host.c (the task's C main) calls Query by starting this program: it reads the buffer capacity as a decimal line on stdin and prints the string and a newline if it fits, nothing if not.
import os

fn query(mut data []u8, mut length []int) bool {
	message := 'Here am I'.bytes()
	if length[0] < message.len {
		return false
	}
	for i, b in message {
		data[i] = b
	}
	length[0] = message.len
	return true
}

fn main() {
	line := os.get_line().trim_space()
	if line.len == 0 {
		return
	}
	size := line.int()
	mut data := []u8{len: if size < 16 { 16 } else { size }}
	mut length := [size]
	if query(mut data, mut length) {
		println(data[..length[0]].bytestr())
	}
}
