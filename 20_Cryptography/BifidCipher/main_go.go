// Rosetta Code: Bifid cipher - https://rosettacode.org/wiki/Bifid_cipher
// Based on the Rosetta Code Go solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
package main

import (
	"fmt"
	"math"
	"strings"
)

type koord struct {
	X byte
	Y byte
}

// squareToMaps splits the alphabet into rows of ceil(sqrt(len)) letters and returns the lookup maps.
func squareToMaps(alphabet string) ([][]byte, map[byte]koord, map[koord]byte) {
	size := int(math.Ceil(math.Sqrt(float64(len(alphabet)))))
	var square [][]byte
	eMap := make(map[byte]koord)
	dMap := make(map[koord]byte)
	for i := 0; i < len(alphabet); i += size {
		square = append(square, []byte(alphabet[i:i+size]))
	}
	for x, row := range square {
		for y, v := range row {
			eMap[v] = koord{byte(x), byte(y)}
			dMap[koord{byte(x), byte(y)}] = v
		}
	}
	return square, eMap, dMap
}

// removeSpace removes every character that is not in the square (spaces included).
func removeSpace(text string, square map[byte]koord) string {
	var n strings.Builder
	for _, b := range []byte(text) {
		if _, ok := square[b]; ok {
			n.WriteByte(b)
		}
	}
	return n.String()
}

func encrypt(text string, emap map[byte]koord, dmap map[koord]byte) string {
	text = removeSpace(text, emap)
	var row0, row1 []byte
	for _, b := range []byte(text) {
		xy := emap[b]
		row0 = append(row0, xy.X)
		row1 = append(row1, xy.Y)
	}
	row0 = append(row0, row1...)

	var s strings.Builder
	for i := 0; i < len(row0); i += 2 {
		s.WriteByte(dmap[koord{row0[i], row0[i+1]}])
	}
	return s.String()
}

func decrypt(text string, emap map[byte]koord, dmap map[koord]byte) string {
	text = removeSpace(text, emap)
	var kl []byte
	for _, b := range []byte(text) {
		ki := emap[b]
		kl = append(kl, ki.X, ki.Y)
	}
	l := len(kl) / 2
	k1 := kl[:l]
	k2 := kl[l:]
	var s strings.Builder
	for i := 0; i < l; i++ {
		s.WriteByte(dmap[koord{k1[i], k2[i]}])
	}
	return s.String()
}

func normalize(message string) string {
	return strings.ReplaceAll(strings.ToUpper(message), "J", "I")
}

// display prints the square the way Python's pprint prints a tuple of tuples.
func display(square [][]byte) {
	for i, row := range square {
		parts := make([]string, len(row))
		for j, c := range row {
			parts[j] = "'" + string(c) + "'"
		}
		prefix, suffix := " (", "),"
		if i == 0 {
			prefix = "(("
		}
		if i == len(square)-1 {
			suffix = "))"
		}
		fmt.Println(prefix + strings.Join(parts, ", ") + suffix)
	}
}

func runTest(message, alphabet string) {
	square, emap, dmap := squareToMaps(alphabet)
	display(square)
	fmt.Println("Message  :", message)
	s := encrypt(message, emap, dmap)
	fmt.Println("Encrypted:", s)
	fmt.Println("Decrypted:", decrypt(s, emap, dmap))
	fmt.Println()
}

func main() {
	typical := "ABCDEFGHIKLMNOPQRSTUVWXYZ"
	example := "BGWKZQPNDSIOAXEFCLUMTHYVR"
	text := "The invasion will start on the first of January"
	runTest("ATTACKATDAWN", typical)
	runTest("FLEEATONCE", example)
	runTest("FLEEATONCE", typical)
	runTest(normalize(text), "PLAYFIREXMBCDGHKNOQSTUVWZ")
	runTest(strings.ToUpper(text), "ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789")
}
