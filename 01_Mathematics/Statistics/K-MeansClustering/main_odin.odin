// Rosetta Code: K-means++ clustering - https://rosettacode.org/wiki/K-means++_clustering
// Transliterated from main_go.go (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Shared data (D29): the minstd generator (state starts at 1); a normal value is the sum of 12 uniform values minus 6, and each coordinate is rounded to 1/16, so no result depends on the last bits of a double.
// Writes the plain-text PPM images origin.ppm and clusters.ppm (D84) and prints a checksum of each.
package main

import "core:fmt"
import "core:math"
import "core:os"
import "core:strings"

state: i64 = 1

next_state :: proc() -> i64 {
	state = state * 48271 % 2147483647
	return state
}

rand_float :: proc() -> f64 {
	return f64(next_state()) / 2147483647
}

rand_int :: proc(n: int) -> int {
	return int(next_state()) % n
}

gauss :: proc(mean: f64, stdv: int) -> f64 {
	total: i64
	for _ in 0 ..< 12 do total += next_state()
	return mean + f64(stdv) * (f64(total) / 2147483647 - 6)
}

to_grid :: proc(v: f64) -> f64 {
	return math.floor(v * 16 + 0.5) / 16
}

R2 :: struct {
	x, y: f64,
}

R2C :: struct {
	using p: R2,
	c:       int, // cluster number
}

// The index of the nearest mean to a given point, and the distance to it.
nearest :: proc(p: R2, mean: []R2) -> (i_min: int, d_min: f64) {
	d_min = math.hypot(p.x - mean[0].x, p.y - mean[0].y)
	for m, i in mean[1:] {
		d := math.hypot(p.x - m.x, p.y - m.y)
		if d < d_min {
			d_min = d
			i_min = i + 1
		}
	}
	return
}

// The ++ part: generates the initial means for the k-means algorithm.
kmpp_seeds :: proc(k: int, data: []R2C) -> []R2 {
	s := make([]R2, k)
	s[0] = data[rand_int(len(data))].p
	d2 := make([]f64, len(data))
	defer delete(d2)
	for i in 1 ..< k {
		sum := 0.0
		for p, j in data {
			_, d_min := nearest(p.p, s[:i])
			d2[j] = d_min * d_min
			sum += d2[j]
		}
		target := rand_float() * sum
		j := 0
		for sum = d2[0]; sum < target; sum += d2[j] do j += 1
		s[i] = data[j].p
	}
	return s
}

// The mean and the number of points of each cluster; an empty cluster keeps the mean 0, 0.
centroids :: proc(mean: []R2, length: []int, data: []R2C) {
	for &m in mean do m = {}
	for &n in length do n = 0
	for p in data {
		mean[p.c].x += p.x
		mean[p.c].y += p.y
		length[p.c] += 1
	}
	for &m, i in mean {
		if length[i] == 0 do continue
		m.x /= f64(length[i])
		m.y /= f64(length[i])
	}
}

// Lloyd's algorithm; mean holds the seeds at the start and the centroids at the end.
k_means :: proc(data: []R2C, mean: []R2, length: []int) {
	for &p in data do p.c, _ = nearest(p.p, mean)
	for {
		centroids(mean, length, data)
		changes := 0
		for &p in data {
			c_min, _ := nearest(p.p, mean)
			if c_min != p.c {
				changes += 1
				p.c = c_min
			}
		}
		if changes == 0 do return
	}
}

// Returns the centroids and the number of points of each cluster.
kmpp :: proc(k: int, data: []R2C) -> ([]R2, []int) {
	mean := kmpp_seeds(k, data)
	length := make([]int, k)
	k_means(data, mean, length)
	return mean, length
}

EC_Param :: struct {
	k, n_points, x_box, y_box, stdv: int,
}

// k origin points are picked in a box; the data are normally distributed around them.
gen_ec_data :: proc(ec: EC_Param) -> (orig: []R2, data: []R2C) {
	orig = make([]R2, ec.k)
	data = make([]R2C, ec.n_points)
	n := 0
	for &o, i in orig {
		o.x = rand_float() * f64(ec.x_box)
		o.y = rand_float() * f64(ec.y_box)
		for _ in 0 ..< ec.n_points / ec.k {
			data[n].x = to_grid(gauss(o.x, ec.stdv))
			data[n].y = to_grid(gauss(o.y, ec.stdv))
			data[n].c = i
			n += 1
		}
	}
	return
}

vis :: proc(ec: EC_Param, data: []R2C, name: string) {
	colors := make([][3]int, ec.k)
	defer delete(colors)
	for &c in colors {
		for &v in c do v = rand_int(10)
	}
	width := ec.x_box + 2 * ec.stdv
	height := ec.y_box + 2 * ec.stdv
	im := make([][3]int, width * height)
	defer delete(im)
	for &c in im do c = {9, 9, 9}
	for p in data {
		imx := int(math.floor(p.x)) + ec.stdv
		imy := int(math.floor(f64(ec.y_box) - p.y)) + ec.stdv
		if imx >= 0 && imx < width && imy >= 0 && imy < height {
			im[imy * width + imx] = colors[p.c]
		}
	}
	text := strings.builder_make()
	defer strings.builder_destroy(&text)
	fmt.sbprintf(&text, "P3\n%d %d\n9\n", width, height)
	checksum := 0
	for c, i in im {
		for v, j in c {
			strings.write_int(&text, v)
			strings.write_byte(&text, '\n' if j == 2 && (i + 1) % width == 0 else ' ')
			checksum = (checksum * 31 + v) % 1000003
		}
	}
	if err := os.write_entire_file(name, text.buf[:]); err != nil {
		fmt.eprintln("cannot write", name, err)
		os.exit(1)
	}
	fmt.printf("Wrote %s: %dx%d, checksum %d\n", name, width, height, checksum)
}

main :: proc() {
	ec := EC_Param{6, 30000, 300, 200, 30}

	origin, data := gen_ec_data(ec)
	vis(ec, data, "origin.ppm")
	fmt.print("\nData set origins:\n    x      y\n")
	for o in origin do fmt.printf("%5.1f  %5.1f\n", o.x, o.y)

	cent, length := kmpp(ec.k, data)

	fmt.print("\nCluster centroids, mean distance from centroid, number of points:\n")
	fmt.print("    x      y  distance  points\n")
	dist := make([]f64, ec.k)
	for p in data do dist[p.c] += math.hypot(p.x - cent[p.c].x, p.y - cent[p.c].y)
	for c, i in cent {
		mean := 0.0 if length[i] == 0 else dist[i] / f64(length[i])
		fmt.printf("%5.1f  %5.1f  %8.1f  %6d\n", c.x, c.y, mean, length[i])
	}
	fmt.println()
	vis(ec, data, "clusters.ppm")
}
