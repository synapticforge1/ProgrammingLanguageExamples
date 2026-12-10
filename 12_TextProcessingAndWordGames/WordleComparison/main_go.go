// Rosetta Code: Wordle comparison - https://rosettacode.org/wiki/Wordle_comparison
// Based on the Rosetta Code Go solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
package main

import "fmt"

// wordle scores each guess letter: 2 = right letter and place, 1 = elsewhere in the answer, 0 = not in the answer.
func wordle(answer, guess []rune) []int {
	n := len(guess)
	answerCopy := append([]rune(nil), answer...)
	result := make([]int, n) // all zero by default
	for i := 0; i < n; i++ {
		if guess[i] == answerCopy[i] {
			answerCopy[i] = 0
			result[i] = 2
		}
	}
	for i := 0; i < n; i++ {
		if result[i] == 2 {
			continue
		}
		for j := 0; j < n; j++ {
			if answerCopy[j] == guess[i] {
				answerCopy[j] = 0
				result[i] = 1
				break
			}
		}
	}
	return result
}

func main() {
	names := []string{"gray", "amber", "green"}
	pairs := [][]string{
		{"ALLOW", "LOLLY"},
		{"CHANT", "LATTE"},
		{"ROBIN", "ALERT"},
		{"ROBIN", "SONIC"},
		{"ROBIN", "ROBIN"},
		{"BULLY", "LOLLY"},
		{"ADAPT", "SÅLÅD"},
		{"Ukraine", "Ukraíne"},
		{"BBAAB", "BBBBBAA"},
		{"BBAABBB", "AABBBAA"},
	}
	fmt.Print("Target -> Guess -> Scores\n\n")
	for _, pair := range pairs {
		a, g := []rune(pair[0]), []rune(pair[1])
		if len(a) != 5 {
			fmt.Printf("%s: Expected 5 character target.\n", pair[0])
		} else if len(g) != 5 {
			fmt.Printf("%s: Expected 5 character guess.\n", pair[1])
		} else {
			res := wordle(a, g)
			nums, words := "", ""
			for i, r := range res {
				if i > 0 {
					nums += ", "
					words += " "
				}
				nums += fmt.Sprint(r)
				words += names[r]
			}
			fmt.Printf("%s -> %s -> [%s] -> %s\n", pair[0], pair[1], nums, words)
		}
	}
}
