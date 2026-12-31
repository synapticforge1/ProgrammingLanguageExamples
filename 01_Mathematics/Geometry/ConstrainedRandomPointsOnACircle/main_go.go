// Rosetta Code: Constrained random points on a circle - https://rosettacode.org/wiki/Constrained_random_points_on_a_circle
// Transliterated from main_py.py (the Rosetta Code Go solution draws to a window or uses its own random numbers, so it cannot give the shared PPM). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Shared data (D29, D84): points from the minstd generator (state starts at 1, state = state * 48271 mod 2147483647, index = state mod 404); writes the 31x31 grid as the plain-text PPM circle.ppm.
package main

import (
	"fmt"
	"os"
	"strings"
)

func main() {
	type pt struct{ x, y int }
	var points []pt
	for y := -15; y <= 15; y++ {
		for x := -15; x <= 15; x++ {
			r2 := x*x + y*y
			if r2 >= 100 && r2 <= 225 {
				points = append(points, pt{x, y})
			}
		}
	}

	var grid [31][31]int
	state := uint64(1)
	for i := 0; i < 100; i++ {
		state = state * 48271 % 2147483647
		p := points[state%uint64(len(points))]
		grid[p.y+15][p.x+15] = 1
	}

	var sb strings.Builder
	sb.WriteString("P3\n31 31\n255\n")
	count := 0
	for _, row := range grid {
		cells := make([]string, 31)
		for x, v := range row {
			if v == 1 {
				cells[x] = "255 0 255"
				count++
			} else {
				cells[x] = "0 0 0"
			}
		}
		sb.WriteString(strings.Join(cells, " "))
		sb.WriteString("\n")
	}
	if err := os.WriteFile("circle.ppm", []byte(sb.String()), 0o644); err != nil {
		panic(err)
	}
	fmt.Printf("Wrote circle.ppm with %d distinct points\n", count)
}
