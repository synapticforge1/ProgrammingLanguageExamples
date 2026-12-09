package main

import (
	"fmt"
	"math"
)

type Pt struct {
	x, y float64
}

type Circle struct {
	x, y, r float64
}

func circlesFromP1P2R(p1, p2 Pt, r float64) (Circle, Circle, error) {
	if r == 0.0 {
		return Circle{}, Circle{}, fmt.Errorf("radius of zero")
	}

	dx, dy := p2.x-p1.x, p2.y-p1.y

	if p1 == p2 {
		return Circle{}, Circle{}, fmt.Errorf("coincident points gives infinite number of Circles")
	}

	q := math.Sqrt(dx*dx + dy*dy)
	if q > 2.0*r {
		return Circle{}, Circle{}, fmt.Errorf("separation of points > diameter")
	}

	x3, y3 := (p1.x+p2.x)/2, (p1.y+p2.y)/2

	d := math.Sqrt(r*r - (q/2)*(q/2))

	c1 := Circle{
		x: x3 - d*dy/q,
		y: y3 + d*dx/q,
		r: math.Abs(r),
	}

	c2 := Circle{
		x: x3 + d*dy/q,
		y: y3 - d*dx/q,
		r: math.Abs(r),
	}

	return c1, c2, nil
}

func main() {
	testCases := []struct {
		p1, p2 Pt
		r      float64
	}{
		{Pt{0.1234, 0.9876}, Pt{0.8765, 0.2345}, 2.0},
		{Pt{0.0000, 2.0000}, Pt{0.0000, 0.0000}, 1.0},
		{Pt{0.1234, 0.9876}, Pt{0.1234, 0.9876}, 2.0},
		{Pt{0.1234, 0.9876}, Pt{0.8765, 0.2345}, 0.5},
		{Pt{0.1234, 0.9876}, Pt{0.1234, 0.9876}, 0.0},
	}

	for _, tc := range testCases {
		fmt.Printf("Through points:\n  %+v,\n  %+v\n  and radius %f\nYou can construct the following circles:\n", tc.p1, tc.p2, tc.r)
		c1, c2, err := circlesFromP1P2R(tc.p1, tc.p2, tc.r)
		if err != nil {
			fmt.Printf("  ERROR: %s\n\n", err)
		} else {
			fmt.Printf("  %+v\n  %+v\n\n", c1, c2)
		}
	}
}
