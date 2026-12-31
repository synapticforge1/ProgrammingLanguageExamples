// Rosetta Code: Text processing/Max licenses in use - https://rosettacode.org/wiki/Text_processing/Max_licenses_in_use
// Based on the Rosetta Code Go solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
package main

import (
	"bufio"
	"bytes"
	"fmt"
	"log"
	"os"
)

const (
	filename   = "rsc/mlijobs.txt"
	inoutField = 1
	timeField  = 3
	numFields  = 7
)

func main() {
	file, err := os.Open(filename)
	if err != nil {
		log.Fatal(err)
	}
	defer file.Close()
	var ml, out int
	var mlTimes []string
	in := []byte("IN")
	s := bufio.NewScanner(file)
	for s.Scan() {
		f := bytes.Fields(s.Bytes())
		if len(f) != numFields {
			log.Fatal("unexpected format,", len(f), "fields.")
		}
		if bytes.Equal(f[inoutField], in) {
			out--
			if out < 0 {
				log.Fatalf("negative license use at %s", f[timeField])
			}
			continue
		}
		out++
		if out < ml {
			continue
		}

		if out > ml {
			ml = out
			mlTimes = mlTimes[:0]
		}
		mlTimes = append(mlTimes, string(f[timeField]))
	}
	if err = s.Err(); err != nil {
		log.Fatal(err)
	}

	fmt.Printf("Maximum simultaneous license use is %d at the following times:\n", ml)
	for _, t := range mlTimes {
		fmt.Println(" ", t)
	}
}
