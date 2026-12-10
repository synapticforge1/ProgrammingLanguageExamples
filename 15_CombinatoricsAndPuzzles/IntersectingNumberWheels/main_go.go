// Rosetta Code: Intersecting number wheels - https://rosettacode.org/wiki/Intersecting_number_wheels
// Based on the Rosetta Code Go solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
package main

import (
    "fmt"
    "sort"
    "strconv"
    "strings"
)

type wheel struct {
    next   int
    values []string
}

type wheelMap = map[string]wheel

func generate(wheels wheelMap, start string, maxCount int) {
    count := 0
    w := wheels[start]
    for {
        s := w.values[w.next]
        v, err := strconv.Atoi(s)
        w.next = (w.next + 1) % len(w.values)
        wheels[start] = w
        if err == nil {
            fmt.Printf("%d ", v)
            count++
            if count == maxCount {
                fmt.Println("...\n")
                return
            }
        } else {
            for {
                w2 := wheels[s]
                ss := s
                s = w2.values[w2.next]
                w2.next = (w2.next + 1) % len(w2.values)
                wheels[ss] = w2
                v, err = strconv.Atoi(s)
                if err == nil {
                    fmt.Printf("%d ", v)
                    count++
                    if count == maxCount {
                        fmt.Println("...\n")
                        return
                    }
                    break
                }
            }
        }
    }
}

func printWheels(group string) {
    fmt.Println("Intersecting Number Wheel group:")
    fmt.Printf("  %s\n", group)
    fmt.Print("  Generates:\n    ")
}

func main() {
    groups := []string{
        "A: 1 2 3",
        "A: 1 B 2; B: 3 4",
        "A: 1 D D; D: 6 7 8",
        "A: 1 B C; B: 3 4; C: 5 B",
    }
    for _, group := range groups {
        wheels := wheelMap{}
        var names []string
        for _, part := range strings.Split(group, ";") {
            fields := strings.Fields(part)
            name := strings.TrimSuffix(fields[0], ":")
            wheels[name] = wheel{0, fields[1:]}
            names = append(names, name)
        }
        sort.Strings(names)
        printWheels(group)
        generate(wheels, "A", 20)
    }
}
