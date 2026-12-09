package main

import (
	"fmt"
)

type Vector2 struct {
	x float64
	y float64
}

type Projection struct {
	min float64
	max float64
}

type Rectangle struct {
	x float64
	y float64
	w float64
	h float64
}

func dot(v1, v2 Vector2) float64 {
	return v1.x*v2.x + v1.y*v2.y
}

func getAxes(poly [][]float64, axes []Vector2) {
	var vector1, vector2, edge Vector2
	for i := 0; i < len(poly); i++ {
		vector1 = Vector2{poly[i][0], poly[i][1]}
		j := (i + 1) % len(poly)
		vector2 = Vector2{poly[j][0], poly[j][1]}
		edge = Vector2{vector1.x - vector2.x, vector1.y - vector2.y}
		axes[i].x = -edge.y
		axes[i].y = edge.x
	}
}

func projectOntoAxis(poly [][]float64, axis Vector2) Projection {
	vector0 := Vector2{poly[0][0], poly[0][1]}
	min := dot(axis, vector0)
	max := min
	for i := 1; i < len(poly); i++ {
		vector := Vector2{poly[i][0], poly[i][1]}
		p := dot(axis, vector)
		if p < min {
			min = p
		} else if p > max {
			max = p
		}
	}
	return Projection{min, max}
}

func projectionsOverlap(proj1, proj2 Projection) bool {
	return !(proj1.max < proj2.min || proj2.max < proj1.min)
}

func rectToPolygon(r Rectangle) [][]float64 {
	return [][]float64{
		{r.x, r.y},
		{r.x, r.y + r.h},
		{r.x + r.w, r.y + r.h},
		{r.x + r.w, r.y},
	}
}

func polygonOverlapsRect(poly1 [][]float64, rect Rectangle) bool {
	poly2 := rectToPolygon(rect)
	axes1 := make([]Vector2, len(poly1))
	axes2 := make([]Vector2, len(poly2))
	getAxes(poly1, axes1)
	getAxes(poly2, axes2)
	for _, axis := range axes1 {
		proj1 := projectOntoAxis(poly1, axis)
		proj2 := projectOntoAxis(poly2, axis)
		if !projectionsOverlap(proj1, proj2) {
			return false
		}
	}
	for _, axis := range axes2 {
		proj1 := projectOntoAxis(poly1, axis)
		proj2 := projectOntoAxis(poly2, axis)
		if !projectionsOverlap(proj1, proj2) {
			return false
		}
	}
	return true
}

func printPoly(poly [][]float64) {
	fmt.Print("{ ")
	for i, p := range poly {
		fmt.Printf("{%g, %g}", p[0], p[1])
		if i < len(poly)-1 {
			fmt.Print(", ")
		}
	}
	fmt.Println(" }")
}

func main() {
	poly := [][]float64{{0, 0}, {0, 2}, {1, 4}, {2, 2}, {2, 0}}
	rect1 := Rectangle{4, 0, 2, 2}
	rect2 := Rectangle{1, 0, 8, 2}
	fmt.Print("poly  = ")
	printPoly(poly)
	fmt.Printf("rect1 = {%g, %g, %g, %g} => ", rect1.x, rect1.y, rect1.w, rect1.h)
	printPoly(rectToPolygon(rect1))
	fmt.Printf("rect2 = {%g, %g, %g, %g} => ", rect2.x, rect2.y, rect2.w, rect2.h)
	printPoly(rectToPolygon(rect2))
	fmt.Println()
	fmt.Printf("poly and rect1 overlap? %v\n", polygonOverlapsRect(poly, rect1))
	fmt.Printf("poly and rect2 overlap? %v\n", polygonOverlapsRect(poly, rect2))
}
