// Rosetta Code: Word search - https://rosettacode.org/wiki/Word_search
// Based on the Rosetta Code Go solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
package main

import (
	"bufio"
	"fmt"
	"os"
	"strings"
)

var dirs = [][2]int{{1, 0}, {0, 1}, {1, 1}, {1, -1}, {-1, 0}, {0, -1}, {-1, -1}, {-1, 1}}

const (
	nRows    = 10
	nCols    = 10
	gridSize = nRows * nCols
	minWords = 25
)

// Shared generator (same in every language of this example): 32-bit LCG, fixed seed.
var state uint32 = 12345

// rnd returns the next pseudo-random integer in 0..n-1.
func rnd(n int) int {
	state = state*1664525 + 1013904223
	return int((state >> 8) % uint32(n))
}

func shuffle(a []string) {
	for i := len(a) - 1; i > 0; i-- {
		j := rnd(i + 1)
		a[i], a[j] = a[j], a[i]
	}
}

type grid struct {
	numAttempts int
	cells       [nRows][nCols]byte
	solutions   []string
}

func check(err error) {
	if err != nil {
		panic(err)
	}
}

func readWords(fileName string) []string {
	file, err := os.Open(fileName)
	check(err)
	defer file.Close()
	var words []string
	scanner := bufio.NewScanner(file)
	for scanner.Scan() {
		word := strings.ToLower(strings.TrimSpace(scanner.Text()))
		if len(word) < 3 || len(word) > nCols {
			continue
		}
		ok := true
		for i := 0; i < len(word); i++ {
			if word[i] < 'a' || word[i] > 'z' {
				ok = false
				break
			}
		}
		if ok {
			words = append(words, word)
		}
	}
	check(scanner.Err())
	return words
}

func createWordSearch(words []string) *grid {
	var gr *grid
	for numAttempts := 1; numAttempts <= 100; numAttempts++ {
		shuffle(words)
		gr = new(grid)
		for r := range gr.cells {
			for c := range gr.cells[r] {
				gr.cells[r][c] = ' '
			}
		}
		messageLen := gr.placeMessage("Rosetta Code")
		target := gridSize - messageLen
		cellsFilled := 0
		for _, word := range words {
			cellsFilled += gr.tryPlaceWord(word)
			if cellsFilled == target {
				if len(gr.solutions) >= minWords {
					gr.numAttempts = numAttempts
					return gr
				}
				break // grid is full but we didn't pack enough words, start over
			}
		}
	}
	return gr
}

func (gr *grid) placeMessage(msg string) int {
	var clean []byte
	for _, ch := range []byte(strings.ToUpper(msg)) {
		if ch >= 'A' && ch <= 'Z' {
			clean = append(clean, ch)
		}
	}
	messageLen := len(clean)
	if messageLen > 0 && messageLen < gridSize {
		gapSize := gridSize / messageLen
		for i := 0; i < messageLen; i++ {
			pos := i*gapSize + rnd(gapSize+1)
			gr.cells[pos/nCols][pos%nCols] = clean[i]
		}
		return messageLen
	}
	return 0
}

func (gr *grid) tryPlaceWord(word string) int {
	randDir := rnd(len(dirs))
	randPos := rnd(gridSize)
	for d := 0; d < len(dirs); d++ {
		dir := (d + randDir) % len(dirs)
		for p := 0; p < gridSize; p++ {
			pos := (p + randPos) % gridSize
			lettersPlaced := gr.tryLocation(word, dir, pos)
			if lettersPlaced > 0 {
				return lettersPlaced
			}
		}
	}
	return 0
}

func (gr *grid) tryLocation(word string, dir, pos int) int {
	r := pos / nCols
	c := pos % nCols
	length := len(word)
	dc, dr := dirs[dir][0], dirs[dir][1]

	// check bounds
	if (dc == 1 && length+c > nCols) || (dc == -1 && length-1 > c) ||
		(dr == 1 && length+r > nRows) || (dr == -1 && length-1 > r) {
		return 0
	}

	rr, cc, i, overlaps := r, c, 0, 0

	// check cells
	for i < length {
		if gr.cells[rr][cc] != ' ' && gr.cells[rr][cc] != word[i] {
			return 0
		}
		cc += dc
		rr += dr
		i++
	}

	rr, cc, i = r, c, 0
	// place
	for i < length {
		if gr.cells[rr][cc] == word[i] {
			overlaps++
		} else {
			gr.cells[rr][cc] = word[i]
		}
		if i < length-1 {
			cc += dc
			rr += dr
		}
		i++
	}

	lettersPlaced := length - overlaps
	if lettersPlaced > 0 {
		gr.solutions = append(gr.solutions, fmt.Sprintf("%-10s (%d,%d)(%d,%d)", word, c, r, cc, rr))
	}
	return lettersPlaced
}

func printResult(gr *grid) {
	if gr == nil || gr.numAttempts == 0 {
		fmt.Println("No grid to display")
		return
	}
	size := len(gr.solutions)
	fmt.Println("Attempts:", gr.numAttempts)
	fmt.Println("Number of words:", size)
	fmt.Println("\n     0  1  2  3  4  5  6  7  8  9\n")
	for r := 0; r < nRows; r++ {
		fmt.Printf("%d   ", r)
		for c := 0; c < nCols; c++ {
			fmt.Printf(" %c ", gr.cells[r][c])
		}
		fmt.Println()
	}
	fmt.Println()
	for i := 0; i < size-1; i += 2 {
		fmt.Printf("%s   %s\n", gr.solutions[i], gr.solutions[i+1])
	}
	if size%2 == 1 {
		fmt.Println(gr.solutions[size-1])
	}
}

func main() {
	printResult(createWordSearch(readWords("rsc/unixdict.txt")))
}
