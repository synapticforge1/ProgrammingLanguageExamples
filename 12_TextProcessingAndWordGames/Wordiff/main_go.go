// Rosetta Code: Wordiff - https://rosettacode.org/wiki/Wordiff
// Transliterated from main_py.py (Rosetta Code has no Go solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import (
	"bufio"
	"fmt"
	"os"
	"regexp"
	"sort"
	"strings"
)

// Interactive game, run with a fixed script so the output is the same every time: the players'
// line and the moves come from scriptedInput instead of the keyboard, and the start word is fixed.
const startWord = "boat"

var scriptedInput = []string{"alice bob", "coat", "cat", "cart", "dart", "dirt", "dirty", "dusty"}
var scriptPos = 0

// readLine stands in for reading a line: print the prompt and the next scripted line.
func readLine(prompt string) string {
	line := scriptedInput[scriptPos]
	scriptPos++
	fmt.Println(prompt + line)
	return line
}

var wordRegexp = regexp.MustCompile(`^[a-z]{3,}$`)

func loadDictionary(fname string) map[string]bool {
	f, err := os.Open(fname)
	if err != nil {
		fmt.Println("File not found:", fname)
		return map[string]bool{}
	}
	defer f.Close()
	dic := map[string]bool{}
	sc := bufio.NewScanner(f)
	for sc.Scan() {
		w := strings.ToLower(strings.TrimSpace(sc.Text()))
		if wordRegexp.MatchString(w) {
			dic[w] = true
		}
	}
	return dic
}

func capitalize(s string) string {
	if s == "" {
		return s
	}
	return strings.ToUpper(s[:1]) + strings.ToLower(s[1:])
}

func getPlayers() []string {
	names := strings.TrimSpace(readLine("Space separated list of contestants (leave empty for single player): "))
	if names == "" {
		return []string{"User"}
	}
	var out []string
	for _, n := range strings.Fields(names) {
		out = append(out, capitalize(n))
	}
	return out
}

func contains(list []string, w string) bool {
	for _, x := range list {
		if x == w {
			return true
		}
	}
	return false
}

func isWordiff(wordiffs []string, word string, dic map[string]bool, comment bool) bool {
	if !dic[word] {
		if comment {
			fmt.Println("That word is not in my dictionary")
		}
		return false
	}
	if contains(wordiffs, word) {
		if comment {
			fmt.Println("That word was already used.")
		}
		return false
	}
	prev := wordiffs[len(wordiffs)-1]
	if len(word) < len(prev) {
		return isWordiffRemoval(word, prev, comment)
	} else if len(word) > len(prev) {
		return isWordiffInsertion(word, prev, comment)
	}
	return isWordiffChange(word, prev, comment)
}

func isWordiffRemoval(word, prev string, comment bool) bool {
	ans := false
	for i := 0; i < len(prev); i++ {
		if prev[:i]+prev[i+1:] == word {
			ans = true
			break
		}
	}
	if !ans && comment {
		fmt.Println("Word is not derived by removal of one letter.")
	}
	return ans
}

func isWordiffInsertion(word, prev string, comment bool) bool {
	var diff [26]int
	for _, c := range word {
		diff[c-'a']++
	}
	for _, c := range prev {
		diff[c-'a']--
	}
	extra := 0
	for _, d := range diff {
		if d > 0 {
			extra += d
		}
	}
	if extra != 1 {
		if comment {
			fmt.Println("More than one character insertion difference.")
		}
		return false
	}
	ans := false
	for i := 0; i < len(word); i++ {
		if word[:i]+word[i+1:] == prev {
			ans = true
			break
		}
	}
	if !ans && comment {
		fmt.Println("Word is not derived by insertion of one letter.")
	}
	return ans
}

func isWordiffChange(word, prev string, comment bool) bool {
	diffcount := 0
	for i := 0; i < len(word); i++ {
		if word[i] != prev[i] {
			diffcount++
		}
	}
	if diffcount != 1 {
		if comment {
			fmt.Println("More or less than exactly one character changed.")
		}
		return false
	}
	return true
}

// couldHaveGot returns valid alternative words in alphabetical order, at most limit of them.
func couldHaveGot(wordiffs []string, dic map[string]bool, limit int) []string {
	var found []string
	for w := range dic {
		if !contains(wordiffs, w) && isWordiff(wordiffs, w, dic, false) {
			found = append(found, w)
		}
	}
	sort.Strings(found)
	if len(found) > limit {
		found = found[:limit]
	}
	return found
}

func main() {
	fmt.Println("--- WELCOME TO WORDIFF ---")
	fmt.Println("HOW TO PLAY: Enter a word that changes, adds, or removes exactly ONE letter.")
	fmt.Println("Example: CAT -> COAT -> BOAT -> BOT")
	fmt.Println(strings.Repeat("-", 26))

	fmt.Println("Initializing dictionary...")
	dic := loadDictionary("rsc/words.txt")
	if len(dic) == 0 {
		fmt.Println("Dictionary could not be loaded. Please ensure 'rsc/words.txt' exists.")
		return
	}

	// The start word must be three or four letters long
	if !dic[startWord] || (len(startWord) != 3 && len(startWord) != 4) {
		panic("bad start word")
	}
	wordiffs := []string{startWord}

	players := getPlayers()
	fmt.Printf("\nStarting word: %s\n", startWord)

	for turn := 0; ; turn++ {
		name := players[turn%len(players)]
		word := strings.ToLower(strings.TrimSpace(readLine(fmt.Sprintf("%s (%s): ", name, wordiffs[len(wordiffs)-1]))))
		if isWordiff(wordiffs, word, dic, true) {
			wordiffs = append(wordiffs, word)
		} else {
			fmt.Printf("\nGAME OVER %s!\n", name)
			suggestions := couldHaveGot(wordiffs, dic, 10)
			if len(suggestions) > 0 {
				fmt.Println("You could have used: " + strings.Join(suggestions, ", "))
			}
			break
		}
	}
}
