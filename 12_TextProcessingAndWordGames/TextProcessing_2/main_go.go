// Rosetta Code: Text processing/2 - https://rosettacode.org/wiki/Text_processing/2
// Based on the Rosetta Code Go solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
package main

import (
	"bufio"
	"fmt"
	"log"
	"os"
	"strconv"
	"strings"
)

const (
	filename = "rsc/readings.txt"
	readings = 24             // per line
	fields   = readings*2 + 1 // per line
)

func main() {
	file, err := os.Open(filename)
	if err != nil {
		log.Fatal(err)
	}
	defer file.Close()
	count, invalid, allGood := 0, 0, 0
	// dates in first-seen order, with how often each occurs
	m := make(map[string]int)
	var order []string
	s := bufio.NewScanner(file)
	for s.Scan() {
		count++
		f := strings.Fields(s.Text())
		if len(f) != fields {
			invalid++
			continue
		}
		if m[f[0]] == 0 {
			order = append(order, f[0])
		}
		m[f[0]]++
		good := 0
		for i := 1; i < fields; i += 2 {
			flag, err := strconv.Atoi(f[i+1])
			if err != nil {
				log.Fatal(err)
			}
			if flag >= 1 { // value is good
				good++
			}
		}
		if good == readings {
			allGood++
		}
	}
	if err := s.Err(); err != nil {
		log.Fatal(err)
	}

	fmt.Println("File = " + filename)
	fmt.Println("\nDuplicated dates:")
	for _, d := range order {
		if m[d] > 1 {
			fmt.Printf("  %s (%d times)\n", d, m[d])
		}
	}
	fmt.Printf("\nTotal number of records   : %d\n", count)
	fmt.Printf("Number of invalid records : %d (%.2f%%)\n", invalid, float64(invalid)/float64(count)*100)
	fmt.Printf("Number which are all good : %d (%.2f%%)\n", allGood, float64(allGood)/float64(count)*100)
}
