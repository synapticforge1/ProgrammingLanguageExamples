// Rosetta Code: Find the intersection of a line with a plane - https://rosettacode.org/wiki/Find_the_intersection_of_a_line_with_a_plane
// Based on the Rosetta Code Go solution (GFDL 1.3), adapted to the shared test data and output text. See ATTRIBUTION.md.
package main

import (
	"fmt"
	"strconv"
	"strings"
)

type Vector3D struct{ x, y, z float64 }

func (v *Vector3D) Add(w *Vector3D) *Vector3D {
	return &Vector3D{v.x + w.x, v.y + w.y, v.z + w.z}
}

func (v *Vector3D) Sub(w *Vector3D) *Vector3D {
	return &Vector3D{v.x - w.x, v.y - w.y, v.z - w.z}
}

func (v *Vector3D) Mul(s float64) *Vector3D {
	return &Vector3D{s * v.x, s * v.y, s * v.z}
}

func (v *Vector3D) Dot(w *Vector3D) float64 {
	return v.x*w.x + v.y*w.y + v.z*w.z
}

// shortest round-trip form, plus ".0" on a whole number, like Python's repr
func fmtF(x float64) string {
	if x == 0 {
		x = 0
	}
	s := strconv.FormatFloat(x, 'g', -1, 64)
	if !strings.ContainsAny(s, ".e") {
		s += ".0"
	}
	return s
}

func (v *Vector3D) String() string {
	return fmt.Sprintf("[%s, %s, %s]", fmtF(v.x), fmtF(v.y), fmtF(v.z))
}

func intersectPoint(rayVector, rayPoint, planeNormal, planePoint *Vector3D) *Vector3D {
	diff := rayPoint.Sub(planePoint)
	prod1 := diff.Dot(planeNormal)
	prod2 := rayVector.Dot(planeNormal)
	prod3 := prod1 / prod2
	return rayPoint.Sub(rayVector.Mul(prod3))
}

func main() {
	rv := &Vector3D{0.0, -1.0, -1.0}
	rp := &Vector3D{0.0, 0.0, 10.0}
	pn := &Vector3D{0.0, 0.0, 1.0}
	pp := &Vector3D{0.0, 0.0, 5.0}
	ip := intersectPoint(rv, rp, pn, pp)
	fmt.Println("intersection at", ip)
}
