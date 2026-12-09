package main

import (
	"fmt"
	"math"
)

type Point struct {
	x float64
	y float64
}

func length(ax float64, ay float64) float64 {
	return math.Max(math.Abs(ax), math.Abs(ay))
}

func compareLengths(ax float64, ay float64, bx float64, by float64) int {
	lenA := length(ax, ay)
	lenB := length(bx, by)
	if lenA < lenB {
		return -1
	} else if lenA > lenB {
		return 1
	} else {
		return 0
	}
}

func rectanglesOverlap(a0 Point, a1 Point, b0 Point, b1 Point) bool {
	return (math.Min(a0.x, a1.x) <= math.Max(b0.x, b1.x)) &&
		(math.Min(b0.x, b1.x) <= math.Max(a0.x, a1.x)) &&
		(math.Min(a0.y, a1.y) <= math.Max(b0.y, b1.y)) &&
		(math.Min(b0.y, b1.y) <= math.Max(a0.y, a1.y))
}

func segmentParameters(a0 Point, a1 Point, b0 Point, b1 Point) (float64, float64) {
	axdiff := a1.x - a0.x
	aydiff := a1.y - a0.y
	bxdiff := b1.x - b0.x
	bydiff := b1.y - b0.y
	denom := (axdiff * bydiff) - (aydiff * bxdiff)
	anumer := ((bxdiff * a0.y) - (bydiff * a0.x) +
		(b0.x * b1.y) - (b1.x * b0.y))
	ta := anumer / denom
	if 0.0 <= ta && ta <= 1.0 {
		bnumer := -((axdiff * b0.y) - (aydiff * b0.x) +
			(a0.x * a1.y) - (a1.x * a0.y))
		tb := bnumer / denom
		if 0.0 <= tb && tb <= 1.0 {
			return ta, tb
		}
	}
	return 0, 0
}

type SPower struct {
	c0 float64
	c1 float64
	c2 float64
}

func (s SPower) val(t float64) float64 {
	return (s.c0+(s.c1*t))*(1.0-t) + (s.c2 * t)
}

func (s SPower) centerCoef(t0 float64, t1 float64) float64 {
	return s.c1 * ((t1-t0-t0)*t1 + (t0 * t0))
}

func (s SPower) criticalPoints() map[float64]bool {
	critPoints := make(map[float64]bool)
	if s.c1 != 0 {
		if s.c0 == s.c2 {
			critPoints[0.5] = true
		} else {
			t := (0.5 * (s.c2 + s.c1 - s.c0)) / s.c1
			if 0.0 < t && t < 1.0 {
				critPoints[t] = true
			}
		}
	}
	return critPoints
}

type Curve struct {
	x SPower
	y SPower
}

func (c Curve) val(t float64) Point {
	return Point{c.x.val(t), c.y.val(t)}
}

func (c Curve) criticalPoints() map[float64]bool {
	critPoints := make(map[float64]bool)
	xCritPoints := c.x.criticalPoints()
	yCritPoints := c.y.criticalPoints()
	for t := range xCritPoints {
		critPoints[t] = true
	}
	for t := range yCritPoints {
		critPoints[t] = true
	}
	return critPoints
}

type Portion struct {
	curve  Curve
	t0     float64
	t1     float64
	endpt0 Point
	endpt1 Point
}

func (p Portion) flatEnough(tol float64) bool {
	xCenterCoef := p.curve.x.centerCoef(p.t0, p.t1)
	yCenterCoef := p.curve.y.centerCoef(p.t0, p.t1)
	xLen := p.endpt1.x - p.endpt0.x
	yLen := p.endpt1.y - p.endpt0.y
	return compareLengths(0.25*xCenterCoef, 0.25*yCenterCoef, tol*xLen, tol*yLen) <= 0
}

func (p Portion) split(numPieces int) []Portion {
	pieces := make([]Portion, numPieces)
	k := 1.0 / float64(numPieces)
	ts := make([]float64, numPieces-1)
	vals := make([]Point, numPieces-1)
	for i := 1; i <= numPieces-1; i++ {
		ts[i-1] = (1.0-(k*float64(i)))*p.t0 + (k*float64(i))*p.t1
		vals[i-1] = p.curve.val(ts[i-1])
	}
	ts = append([]float64{p.t0}, append(ts, p.t1)...)
	vals = append([]Point{p.endpt0}, append(vals, p.endpt1)...)
	for i := 0; i < numPieces; i++ {
		pieces[i] = Portion{p.curve, ts[i], ts[i+1], vals[i], vals[i+1]}
	}
	return pieces
}

func findIntersections(p Curve, q Curve, tol float64) []float64 {
	tp := []float64{0.0}
	for t := range p.criticalPoints() {
		tp = append(tp, t)
	}
	tp = append(tp, 1.0)
	tq := []float64{0.0}
	for t := range q.criticalPoints() {
		tq = append(tq, t)
	}
	tq = append(tq, 1.0)
	workload := make([]Portion, 0)
	for i := 0; i < len(tp)-1; i++ {
		for j := 0; j < len(tq)-1; j++ {
			pportion := Portion{p, tp[i], tp[i+1], p.val(tp[i]), p.val(tp[i+1])}
			qportion := Portion{q, tq[j], tq[j+1], q.val(tq[j]), q.val(tq[j+1])}
			workload = append(workload, pportion, qportion)
		}
	}
	intersections := make([]float64, 0)
	for len(workload) != 0 {
		pportion := workload[0]
		workload = workload[1:]
		if rectanglesOverlap(pportion.endpt0, pportion.endpt1, qportion.endpt0, qportion.endpt1) {
			if pportion.flatEnough(tol) {
				if qportion.flatEnough(tol) {
					tp, tq := segmentParameters(pportion.endpt0, pportion.endpt1, qportion.endpt0, qportion.endpt1)
					if tp != 0 || tq != 0 {
						tp = (1-tp)*pportion.t0 + tp*pportion.t1
						tq = (1-tq)*qportion.t0 + tq*qportion.t1
						intersections = append(intersections, tp, tq)
					}
				} else {
					workload = append(workload, qportion.split(2)...)
				}
			} else {
				if qportion.flatEnough(tol) {
					workload = append(workload, pportion.split(2)...)
				} else {
					workload = append(workload, pportion.split(2)...)
					workload = append(workload, qportion.split(2)...)
				}
			}
		}
	}
	return intersections
}

func main() {
	flatnessTolerance := 0.0001
	minimumSpacing := 0.000001
	p := Curve{
		x: SPower{c0: -1.0, c1: 0.0, c2: 1.0},
		y: SPower{c0: 0.0, c1: 10.0, c2: 0.0},
	}
	q := Curve{
		x: SPower{c0: 2.0, c1: -8.0, c2: 2.0},
		y: SPower{c0: 1.0, c1: 2.0, c2: 3.0},
	}
	intersections := make(map[float64][4]float64)
	for i := 0; i < len(findIntersections(p, q, flatnessTolerance)); i += 2 {
		tp := findIntersections(p, q, flatnessTolerance)[i]
		tq := findIntersections(p, q, flatnessTolerance)[i+1]
		pval := p.val(tp)
		qval := q.val(tq)
		valid := true
		for _, intersection := range intersections {
			if minimumSpacing > length(pval.x-intersection[1], pval.y-intersection[2]) &&
				minimumSpacing > length(qval.x-intersection[3], qval.y-intersection[4]) {
				valid = false
				break
			}
		}
		if valid {
			intersections[tp] = [4]float64{tp, pval.x, pval.y, tq, qval.x, qval.y}
		}
	}
	fmt.Println()
	fmt.Println("          convex up                ", "                   convex left")
	for _, intersection := range intersections {
		fmt.Printf(" %11.8f   (%11.8f, %11.8f)     %11.8f   (%11.8f, %11.8f)\n",
			intersection[0], intersection[1], intersection[2], intersection[3], intersection[4], intersection[5])
	}
	fmt.Println()
}
