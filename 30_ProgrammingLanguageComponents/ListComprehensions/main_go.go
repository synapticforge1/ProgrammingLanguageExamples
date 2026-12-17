// Rosetta Code: List comprehensions - https://rosettacode.org/wiki/List_comprehensions
// Based on the Rosetta Code Go solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Triples1 is the RC solution (sequences of sequences); Triples2 (bind) and Triples3 (filter a product) are added.
package main

import (
    "fmt"
    "strings"
)

type (
    seq  []int
    sofs []seq
)

func newSeq(start, end int) seq {
    if end < start {
        end = start
    }
    s := make(seq, end-start+1)
    for i := 0; i < len(s); i++ {
        s[i] = start + i
    }
    return s
}

func newSofs() sofs {
    return sofs{seq{}}
}

func (s sofs) listComp(in seq, expr func(sofs, seq) sofs, pred func(seq) bool) sofs {
    var s2 sofs
    for _, t := range expr(s, in) {
        if pred(t) {
            s2 = append(s2, t)
        }
    }
    return s2
}

func (s sofs) build(t seq) sofs {
    var u sofs
    for _, ss := range s {
        for _, tt := range t {
            uu := make(seq, len(ss))
            copy(uu, ss)
            uu = append(uu, tt)
            u = append(u, uu)
        }
    }
    return u
}

// bind is the list monad's bind: map f over xs and concatenate the results.
func bind(xs seq, f func(int) sofs) sofs {
    var out sofs
    for _, x := range xs {
        out = append(out, f(x)...)
    }
    return out
}

func show(label string, ts sofs) {
    parts := make([]string, len(ts))
    for i, t := range ts {
        parts[i] = fmt.Sprintf("(%d, %d, %d)", t[0], t[1], t[2])
    }
    fmt.Printf("%s: [%s]\n", label, strings.Join(parts, ", "))
}

func main() {
    pt := newSofs()
    in := newSeq(1, 20)
    expr := func(s sofs, t seq) sofs {
        return s.build(t).build(t).build(t)
    }
    pred := func(t seq) bool {
        if len(t) != 3 {
            return false
        }
        return t[0]*t[0]+t[1]*t[1] == t[2]*t[2] && t[0] < t[1] && t[1] < t[2]
    }
    pt = pt.listComp(in, expr, pred)
    show("Triples1", pt)

    n := 20
    show("Triples2", bind(newSeq(1, n), func(x int) sofs {
        return bind(newSeq(x, n), func(y int) sofs {
            return bind(newSeq(y, n), func(z int) sofs {
                if x*x+y*y == z*z {
                    return sofs{seq{x, y, z}}
                }
                return nil
            })
        })
    }))

    var t3 sofs
    for a := 1; a <= n; a++ {
        for b := 1; b <= n; b++ {
            for c := 1; c <= n; c++ {
                if a*a+b*b == c*c && a <= b && b <= c {
                    t3 = append(t3, seq{a, b, c})
                }
            }
        }
    }
    show("Triples3", t3)
}
