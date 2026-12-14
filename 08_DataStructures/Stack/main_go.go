// Rosetta Code: Stack - https://rosettacode.org/wiki/Stack
// Based on the Rosetta Code Go solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
package main

import "fmt"

type stack []interface{}

func (k *stack) push(s interface{}) {
    *k = append(*k, s)
}

func (k *stack) pop() (s interface{}, ok bool) {
    if k.empty() {
        return
    }
    last := len(*k) - 1
    s = (*k)[last]
    *k = (*k)[:last]
    return s, true
}

func (k *stack) peek() (s interface{}, ok bool) {
    if k.empty() {
        return
    }
    last := len(*k) - 1
    s = (*k)[last]
    return s, true
}

func (k *stack) empty() bool {
    return len(*k) == 0
}

func main() {
    var s stack
    fmt.Println("empty:", s.empty())
    for i := 1; i <= 3; i++ {
        s.push(i)
        fmt.Println("push", i)
    }
    fmt.Println("empty:", s.empty())
    for !s.empty() {
        popped, _ := s.pop()
        fmt.Println("pop", popped)
    }
    fmt.Println("empty:", s.empty())
}
