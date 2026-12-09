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

func dot(v1, v2 Vector2) float64 {
	return v1.x*v2.x + v1.y*v2.y
}

func getAxes(poly [][]float64, axes []Vector2) {
	var vector1, vector2, edge Vector2
	for i := 0; i < len(poly); i++ {
		vector1 = Vector2{poly[i][0], poly[i][1]}
		j := 0
		if i+1 != len(poly) {
			j = i + 1
		}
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

func polygonsOverlap(poly1, poly2 [][]float64) bool {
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
	for i, vertex := range poly {
		fmt.Printf("{%g, %g}", vertex[0], vertex[1])
		if i < len(poly)-1 {
			fmt.Print(", ")
		}
	}
	fmt.Println(" }")
}

func main() {
	poly1 := [][]float64{{0, 0}, {0, 2}, {1, 4}, {2, 2}, {2, 0}}
	poly2 := [][]float64{{4, 0}, {4, 2}, {5, 4}, {6, 2}, {6, 0}}
	poly3 := [][]float64{{1, 0}, {1, 2}, {5, 4}, {9, 2}, {9, 0}}

	fmt.Println("poly1 =")
	printPoly(poly1)
	fmt.Println("poly2 =")
	printPoly(poly2)
	fmt.Println("poly3 =")
	printPoly(poly3)
	fmt.Println()

	fmt.Printf("poly1 and poly2 overlap? %v\n", polygonsOverlap(poly1, poly2))
	fmt.Printf("poly1 and poly3 overlap? %v\n", polygonsOverlap(poly1, poly3))
	fmt.Printf("poly2 and poly3 overlap? %v\n", polygonsOverlap(poly2, poly3))
}
