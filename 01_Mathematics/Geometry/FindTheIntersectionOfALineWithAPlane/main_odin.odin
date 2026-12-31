// Rosetta Code: Find the intersection of a line with a plane - https://rosettacode.org/wiki/Find_the_intersection_of_a_line_with_a_plane
// Transliterated from main_py.py (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"
import "core:math"

dot :: proc(a, b: [3]f64) -> f64 {
	return a[0] * b[0] + a[1] * b[1] + a[2] * b[2]
}

line_plane_collision :: proc(plane_normal, plane_point, ray_direction, ray_point: [3]f64) -> (psi: [3]f64, ok: bool) {
	epsilon :: 1e-6
	ndotu := dot(plane_normal, ray_direction)
	if math.abs(ndotu) < epsilon {
		return {}, false // no intersection or line is within plane
	}

	w: [3]f64
	for i in 0 ..< 3 {
		w[i] = ray_point[i] - plane_point[i]
	}
	si := -dot(plane_normal, w) / ndotu
	for i in 0 ..< 3 {
		psi[i] = w[i] + si * ray_direction[i] + plane_point[i]
	}
	return psi, true
}

main :: proc() {
	// Define plane
	plane_normal := [3]f64{0, 0, 1}
	plane_point := [3]f64{0, 0, 5} // Any point on the plane

	// Define ray
	ray_direction := [3]f64{0, -1, -1}
	ray_point := [3]f64{0, 0, 10} // Any point along the ray

	psi, ok := line_plane_collision(plane_normal, plane_point, ray_direction, ray_point)
	if ok {
		// the result is whole, so %.1f prints it like Python's repr ("5.0"); adding 0.0 turns -0.0 into 0.0
		fmt.printfln("intersection at [%.1f, %.1f, %.1f]", psi[0] + 0.0, psi[1] + 0.0, psi[2] + 0.0)
	}
}
