// Rosetta Code: Subleq - https://rosettacode.org/wiki/Subleq
// Based on the Rosetta Code Go solution (GFDL 1.3), adapted to the shared test data (rsc/subleqCode.txt). See ATTRIBUTION.md.
package main

import (
	"io"
	"log"
	"os"
	"strconv"
	"strings"
)

func main() {
	// rsc/subleqCode.txt: the number of words, then the words
	text, err := os.ReadFile("rsc/subleqCode.txt")
	if err != nil {
		log.Fatalln("read:", err)
	}
	var mem []int
	for _, f := range strings.Fields(string(text))[1:] {
		n, _ := strconv.Atoi(f)
		mem = append(mem, n)
	}
	for ip := 0; ip >= 0; {
		switch {
		case mem[ip] == -1:
			mem[mem[ip+1]] = readbyte()
		case mem[ip+1] == -1:
			writebyte(mem[mem[ip]])
		default:
			b := mem[ip+1]
			v := mem[b] - mem[mem[ip]]
			mem[b] = v
			if v <= 0 {
				ip = mem[ip+2]
				continue
			}
		}
		ip += 3
	}
}

func readbyte() int {
	var b [1]byte
	if _, err := io.ReadFull(os.Stdin, b[:]); err != nil {
		log.Fatalln("read:", err)
	}
	return int(b[0])
}

func writebyte(b int) {
	if _, err := os.Stdout.Write([]byte{byte(b)}); err != nil {
		log.Fatalln("write:", err)
	}
}
