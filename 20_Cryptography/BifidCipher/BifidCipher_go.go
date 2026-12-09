package main

import (
	"fmt"
	"math"
	"strings"
)

type Square [][]string

func group[T any](it []T, n int) [][]T {
	var grouped [][]T
	for i := 0; i < len(it); i += n {
		end := i + n
		if end > len(it) {
			end = len(it)
		}
		grouped = append(grouped, it[i:end])
	}
	return grouped
}

func polybiusSquare(alphabet string) Square {
	size := int(math.Ceil(math.Sqrt(float64(len(alphabet)))))
	groups := group(strings.Split(alphabet, ""), size)
	square := make(Square, len(groups))
	for i, grp := range groups {
		square[i] = grp
	}
	return square
}

func polybiusMap(square Square) map[string][2]int {
	mapping := make(map[string][2]int)
	for i, row := range square {
		for j, char := range row {
			mapping[char] = [2]int{i + 1, j + 1}
		}
	}
	return mapping
}

func encrypt(message string, square Square) string {
	_map := polybiusMap(square)
	var encrypted []string
	for _, c := range message {
		if pos, ok := _map[string(c)]; ok {
			encrypted = append(encrypted, square[pos[0]-1][pos[1]-1])
		}
	}
	return strings.Join(encrypted, "")
}

func decrypt(message string, square Square) string {
	_map := polybiusMap(square)
	var decrypted []string
	for _, c := range message {
		if pos, ok := _map[string(c)]; ok {
			decrypted = append(decrypted, square[pos[0]-1][pos[1]-1])
		}
	}
	return strings.Join(decrypted, "")
}

func normalize(message string) string {
	return strings.Replace(strings.ToUpper(message), "J", "I", -1)
}

func main() {
	typicalAlphabet := "ABCDEFGHIKLMNOPQRSTUVWXYZ"
	exampleAlphabet := "BGWKZQPNDSIOAXEFCLUMTHYVR"
	typicalPolybiusSquare := polybiusSquare(typicalAlphabet)
	examplePolybiusSquare := polybiusSquare(exampleAlphabet)

	testCases := []struct {
		message string
		square  Square
	}{
		{"ATTACKATDAWN", typicalPolybiusSquare},
		{"FLEEATONCE", examplePolybiusSquare},
		{"FLEEATONCE", typicalPolybiusSquare},
		{normalize("The invasion will start on the first of January"), polybiusSquare("PLAYFIREXMBCDGHKNOQSTUVWZ")},
		{"THE INVASION WILL START ON THE FIRST OF JANUARY", polybiusSquare(typicalAlphabet)},
	}

	for _, testCase := range testCases {
		fmt.Printf("Square:\n%v\n", testCase.square)
		fmt.Printf("Message  : %s\n", testCase.message)
		encrypted := encrypt(testCase.message, testCase.square)
		fmt.Printf("Encrypted: %s\n", encrypted)
		decrypted := decrypt(encrypted, testCase.square)
		fmt.Printf("Decrypted: %s\n\n", decrypted)
	}
}
