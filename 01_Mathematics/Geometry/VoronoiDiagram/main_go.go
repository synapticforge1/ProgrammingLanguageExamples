// Rosetta Code: Voronoi diagram - https://rosettacode.org/wiki/Voronoi_diagram
// Transliterated from main_py.py (the Rosetta Code Go solution draws its own anti-aliased image with floating-point distances and its own random numbers, so it cannot give the shared PPM). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Shared data (D29, D84): sites and colours from the minstd generator (state starts at 1, state = state * 48271 mod 2147483647, each value = state mod range, drawn as x, y, r, g, b per site); nearest site by squared integer distance, ties to the lowest index; writes the 60x60 image as the plain-text PPM voronoi.ppm.
package main

import (
	"fmt"
	"os"
	"strings"
)

const W, H, N = 60, 60, 12

var state uint64 = 1

func nextValue(limit int) int {
	state = state * 48271 % 2147483647
	return int(state % uint64(limit))
}

func main() {
	var nx, ny, nr, ng, nb [N]int
	for i := 0; i < N; i++ {
		nx[i] = nextValue(W)
		ny[i] = nextValue(H)
		nr[i] = nextValue(256)
		ng[i] = nextValue(256)
		nb[i] = nextValue(256)
	}
	var sb strings.Builder
	fmt.Fprintf(&sb, "P3\n%d %d\n255\n", W, H)
	for y := 0; y < H; y++ {
		for x := 0; x < W; x++ {
			dmin := (nx[0]-x)*(nx[0]-x) + (ny[0]-y)*(ny[0]-y)
			j := 0
			for i := 1; i < N; i++ {
				d := (nx[i]-x)*(nx[i]-x) + (ny[i]-y)*(ny[i]-y)
				if d < dmin {
					dmin = d
					j = i
				}
			}
			if x > 0 {
				sb.WriteByte(' ')
			}
			fmt.Fprintf(&sb, "%d %d %d", nr[j], ng[j], nb[j])
		}
		sb.WriteByte('\n')
	}
	if err := os.WriteFile("voronoi.ppm", []byte(sb.String()), 0o644); err != nil {
		panic(err)
	}
	fmt.Printf("Wrote voronoi.ppm with %d sites\n", N)
}
