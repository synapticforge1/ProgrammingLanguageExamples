// Rosetta Code: Read a specific line from a file - https://rosettacode.org/wiki/Read_a_specific_line_from_a_file
// Based on the Rosetta Code Go solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Changed from the RC code: the file is rsc/input.txt and the messages are the shared ones.
package main

import (
	"bufio"
	"errors"
	"fmt"
	"io"
	"os"
	"strings"
)

func main() {
	if line, err := rsl("rsc/input.txt", 7); err == nil {
		line = strings.TrimSpace(line)
		if line == "" {
			fmt.Println("The seventh line is empty")
		} else {
			fmt.Println("The seventh line is : " + line)
		}
	} else {
		fmt.Println("rsl:", err)
	}
}

func rsl(fn string, n int) (string, error) {
	if n < 1 {
		return "", fmt.Errorf("invalid request: line %d", n)
	}
	f, err := os.Open(fn)
	if err != nil {
		return "", err
	}
	defer f.Close()
	bf := bufio.NewReader(f)
	var line string
	for lnum := 0; lnum < n; lnum++ {
		line, err = bf.ReadString('\n')
		if err == io.EOF && line != "" && lnum == n-1 {
			break // last line without a newline
		}
		if err == io.EOF {
			switch lnum {
			case 0:
				return "", errors.New("no lines in file")
			case 1:
				return "", errors.New("only 1 line")
			default:
				return "", fmt.Errorf("only %d lines", lnum)
			}
		}
		if err != nil {
			return "", err
		}
	}
	return line, nil
}
