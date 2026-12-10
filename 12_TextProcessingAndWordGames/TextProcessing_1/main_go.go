// Rosetta Code: Text processing/1 - https://rosettacode.org/wiki/Text_processing/1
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
	var (
		badRun, maxRun   int
		badDate, maxDate string
		fileSum          float64
		fileAccept       int
	)
	endBadRun := func(date string) {
		if badRun > maxRun {
			maxRun = badRun
			maxDate = date
		}
		badRun = 0
	}
	s := bufio.NewScanner(file)
	s.Buffer(make([]byte, 1<<20), 1<<20)
	for s.Scan() {
		f := strings.Fields(s.Text())
		if len(f) == 0 {
			continue
		}
		badDate = f[0]
		if len(f) != fields {
			fmt.Printf("Line:  %s does not have 49 fields and has been ignored\n", f[0])
			continue
		}
		var accept int
		var sum float64
		for i := 1; i < fields; i += 2 {
			flag, err := strconv.Atoi(f[i+1])
			if err != nil {
				log.Fatal(err)
			}
			if flag <= 0 { // value is bad
				badRun++
			} else { // value is good
				endBadRun(f[0])
				value, err := strconv.ParseFloat(f[i], 64)
				if err != nil {
					log.Fatal(err)
				}
				sum += value
				accept++
			}
		}
		avg := 0.0
		if accept > 0 {
			avg = sum / float64(accept)
		}
		fmt.Printf("Line:  %s  Reject: %2d  Accept: %2d  Line_tot: %7.3f  Line_avg: %7.3f\n",
			f[0], readings-accept, accept, sum, avg)
		fileSum += sum
		fileAccept += accept
	}
	if err := s.Err(); err != nil {
		log.Fatal(err)
	}
	endBadRun(badDate)

	average := 0.0
	if fileAccept > 0 {
		average = fileSum / float64(fileAccept)
	}
	fmt.Println("\nFile     = readings.txt")
	fmt.Printf("Total    = %7.3f\n", fileSum)
	fmt.Println("Readings =", fileAccept)
	fmt.Printf("Average  = %-7.3f\n", average)
	fmt.Printf("\nMaximum run of %d consecutive false readings\n", maxRun)
	fmt.Printf("ends at line starting with date: %s\n", maxDate)
}
