// Rosetta Code: Subleq - https://rosettacode.org/wiki/Subleq
// Transliterated from main_go.go (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"
import "core:os"
import "core:strconv"
import "core:strings"

subleq :: proc(code: []int) {
	ip := 0
	for ip >= 0 {
		next_ip := ip + 3
		a, b, c := code[ip], code[ip + 1], code[ip + 2]
		if a == -1 {
			buf: [1]byte
			n, _ := os.read(os.stdin, buf[:])
			code[b] = n == 1 ? int(buf[0]) : -1
		} else if b == -1 {
			fmt.printf("%c", rune(code[a]))
		} else {
			code[b] -= code[a]
			if code[b] <= 0 {
				next_ip = c
			}
		}
		ip = next_ip
	}
}

main :: proc() {
	data, err := os.read_entire_file_from_path("rsc/subleqCode.txt", context.allocator)
	if err != nil {
		fmt.eprintln("cannot read rsc/subleqCode.txt")
		os.exit(1)
	}
	// rsc/subleqCode.txt: the number of words, then the words
	words := strings.fields(string(data))
	code := make([]int, len(words) - 1)
	for i in 1 ..< len(words) {
		code[i - 1], _ = strconv.parse_int(words[i])
	}
	subleq(code)
}
