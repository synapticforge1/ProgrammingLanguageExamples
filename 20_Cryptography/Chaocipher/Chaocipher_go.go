package main

import (
	"fmt"
	"strings"
)

func main() {
	lalpha := "HXUCZVAMDSLKPEFJRIGTWOBNYQ"
	ralpha := "PTLNBQDEOYSFAVZKGJRIHWXUMC"
	msg := "WELLDONEISBETTERTHANWELLSAID"
	fmt.Println("L:", lalpha)
	fmt.Println("R:", ralpha)
	fmt.Println("I:", msg)
	fmt.Println("O:", doChao(msg, lalpha, ralpha, 1, 0), "\n")
	doChao(msg, lalpha, ralpha, 1, 1)
}

func doChao(msg, lalpha, ralpha string, en, show int) string {
	msg = correctCase(msg)
	out := ""
	if show != 0 {
		fmt.Println(strings.Repeat("=", 54))
		fmt.Println(strings.Repeat(" ", 10) + "left:" + strings.Repeat(" ", 21) + "right: ")
		fmt.Println(strings.Repeat("=", 54))
		fmt.Println(lalpha, ralpha, "\n")
	}
	for _, L := range msg {
		var newLalpha, newRalpha string
		if en != 0 {
			newLalpha, newRalpha = rotateWheels(lalpha, ralpha, L)
			out += string(newLalpha[0])
		} else {
			newRalpha, newLalpha = rotateWheels(ralpha, lalpha, L)
			out += string(newRalpha[0])
		}
		lalpha, ralpha = scrambleWheels(newLalpha, newRalpha)
		if show != 0 {
			fmt.Println(lalpha, ralpha)
		}
	}
	return out
}

func correctCase(s string) string {
	return strings.ToUpper(s)
}

func permu(alp string, num int) string {
	return reverse(alp[:num]) + alp[num:]
}

func rotateWheels(lalph, ralph string, key rune) (string, string) {
	newin := strings.IndexRune(ralph, key)
	return permu(lalph, newin), permu(ralph, newin)
}

func scrambleWheels(lalph, ralph string) (string, string) {
	lalph = string(lalph[0]) + lalph[2:14] + string(lalph[1]) + lalph[14:]
	ralph = ralph[1:3] + ralph[4:15] + string(ralph[3]) + ralph[15:] + string(ralph[0])
	return lalph, ralph
}

func reverse(s string) string {
	runes := []rune(s)
	for i, j := 0, len(runes)-1; i < j; i, j = i+1, j-1 {
		runes[i], runes[j] = runes[j], runes[i]
	}
	return string(runes)
}
