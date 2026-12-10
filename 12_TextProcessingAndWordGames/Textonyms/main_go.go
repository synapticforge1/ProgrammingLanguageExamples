// Rosetta Code: Textonyms - https://rosettacode.org/wiki/Textonyms
// Based on the Rosetta Code Go solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
package main

import (
	"bufio"
	"fmt"
	"io"
	"log"
	"os"
	"sort"
	"strings"
	"unicode"
)

func main() {
	log.SetFlags(0)
	log.SetPrefix("textonyms: ")

	wordlist := "rsc/unixdict.txt"
	t := NewTextonym(phoneMap)
	_, err := ReadFromFile(t, wordlist)
	if err != nil {
		log.Fatal(err)
	}
	t.Report(os.Stdout, wordlist)
	t.Interact(os.Stdout, []string{"269", "paw", "home", "12", "9999999999", ""})
}

// phoneMap is the digit to letter mapping of a typical phone.
var phoneMap = map[byte][]rune{
	'2': []rune("ABC"),
	'3': []rune("DEF"),
	'4': []rune("GHI"),
	'5': []rune("JKL"),
	'6': []rune("MNO"),
	'7': []rune("PQRS"),
	'8': []rune("TUV"),
	'9': []rune("WXYZ"),
}

// ReadFromFile is a generic convience function that allows the use of a
// filename with an io.ReaderFrom and handles errors related to open and
// closing the file.
func ReadFromFile(r io.ReaderFrom, filename string) (int64, error) {
	f, err := os.Open(filename)
	if err != nil {
		return 0, err
	}
	n, err := r.ReadFrom(f)
	if cerr := f.Close(); err == nil && cerr != nil {
		err = cerr
	}
	return n, err
}

type Textonym struct {
	numberMap map[string][]string // map numeric string into words
	letterMap map[rune]byte       // map letter to digit
	total     int                 // total number of words read
	count     int                 // total number of words in numberMap
	textonyms int                 // number of numeric strings with >1 words
}

func NewTextonym(dm map[byte][]rune) *Textonym {
	lm := make(map[rune]byte, 26)
	for d, ll := range dm {
		for _, l := range ll {
			lm[l] = d
		}
	}
	return &Textonym{letterMap: lm}
}

func (t *Textonym) ReadFrom(r io.Reader) (n int64, err error) {
	t.numberMap = make(map[string][]string)
	buf := make([]byte, 0, 32)
	sc := bufio.NewScanner(r)
	sc.Split(bufio.ScanWords)
scan:
	for sc.Scan() {
		buf = buf[:0]
		word := strings.ToLower(sc.Text())
		t.total++

		// XXX we only bother approximating the number of bytes
		// consumed. This isn't used in the calling code and was
		// only included to match the io.ReaderFrom interface.
		n += int64(len(word)) + 1

		for _, r := range word {
			d, ok := t.letterMap[unicode.ToUpper(r)]
			if !ok {
				continue scan
			}
			buf = append(buf, d)
		}
		num := string(buf)
		t.numberMap[num] = append(t.numberMap[num], word)
		t.count++
		if len(t.numberMap[num]) == 2 {
			t.textonyms++
		}
	}
	return n, sc.Err()
}

func (t *Textonym) Most() (most int, subset map[string][]string) {
	for k, v := range t.numberMap {
		switch {
		case len(v) > most:
			subset = make(map[string][]string)
			most = len(v)
			fallthrough
		case len(v) == most:
			subset[k] = v
		}
	}
	return most, subset
}

func (t *Textonym) Report(w io.Writer, name string) {
	fmt.Fprintf(w, "Read %v words from '%s'\n", t.total, name)
	fmt.Fprintf(w, `
There are %v words in %s which can be represented by the Textonyms mapping.
They require %v digit combinations to represent them.
%v digit combinations represent Textonyms.
`,
		t.count, name, len(t.numberMap), t.textonyms)

	n, sub := t.Most()
	fmt.Fprintln(w, "\nThe numbers mapping to the most words map to",
		n, "words each:")
	keys := make([]string, 0, len(sub))
	for k := range sub {
		keys = append(keys, k)
	}
	sort.Strings(keys)
	for _, k := range keys {
		fmt.Fprintf(w, "  %s maps to: %s\n", k, strings.Join(sub[k], ", "))
	}
}

// Interact plays fixed moves instead of reading the keyboard, so the output is deterministic.
func (t *Textonym) Interact(w io.Writer, moves []string) {
	for _, inp := range moves {
		fmt.Fprintf(w, "\nType a number or a word to get the translation and textonyms: %s\n", inp)
		inp = strings.ToLower(strings.TrimSpace(inp))
		if inp == "" {
			fmt.Fprintln(w, "Thank you")
			return
		}
		if strings.Trim(inp, "23456789") == "" {
			if v, ok := t.numberMap[inp]; ok {
				fmt.Fprintf(w, "  Number %s has the following textonyms in the dictionary: %s\n", inp, strings.Join(v, ", "))
			} else {
				fmt.Fprintf(w, "  Number %s has no textonyms in the dictionary.\n", inp)
			}
			continue
		}
		num := make([]byte, 0, len(inp))
		for _, r := range inp {
			d, ok := t.letterMap[unicode.ToUpper(r)]
			if !ok {
				num = nil
				break
			}
			num = append(num, d)
		}
		if num == nil {
			fmt.Fprintf(w, "  I don't understand '%s'\n", inp)
			continue
		}
		words := t.numberMap[string(num)]
		not := "n't"
		for _, x := range words {
			if x == inp {
				not = ""
			}
		}
		fmt.Fprintf(w, "  Word %s is%s in the dictionary and is number %s with textonyms: %s\n", inp, not, num, strings.Join(words, ", "))
	}
}
