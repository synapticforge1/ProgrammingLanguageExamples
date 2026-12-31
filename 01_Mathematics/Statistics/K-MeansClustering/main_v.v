// Rosetta Code: K-means++ clustering - https://rosettacode.org/wiki/K-means++_clustering
// Based on the Rosetta Code V solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Shared data (D29): the minstd generator (state starts at 1); a normal value is the sum of 12 uniform values minus 6, and each coordinate is rounded to 1/16, so no result depends on the last bits of an f64.
// Writes the plain-text PPM images origin.ppm and clusters.ppm (D84) and prints a checksum of each. kmeans_pp also returns the cluster number of each point, because the images draw the points in their original order.
module main

import math
import os
import strings

const n_clusters = 6
const n_points = 30000
const x_box = 300
const y_box = 200
const stdv = 30
const width = x_box + 2 * stdv
const height = y_box + 2 * stdv

type Point = []f64

struct Minstd {
mut:
	state i64 = 1
}

fn (mut r Minstd) next() i64 {
	r.state = r.state * 48271 % 2147483647
	return r.state
}

fn (mut r Minstd) f64() f64 {
	return f64(r.next()) / 2147483647.0
}

fn (mut r Minstd) intn(n int) int {
	return int(r.next() % i64(n))
}

fn (mut r Minstd) gauss(mean f64) f64 {
	mut total := i64(0)
	for _ in 0 .. 12 {
		total += r.next()
	}
	return mean + stdv * (f64(total) / 2147483647.0 - 6.0)
}

fn to_grid(v f64) f64 {
	return math.floor(v * 16 + 0.5) / 16
}

fn dist2(a Point, b Point) f64 {
	mut s := 0.0
	for i, x in a {
		d := x - b[i]
		s += d * d
	}
	return s
}

// kmeans_pp clusters points into k clusters and returns the list of
// clusters (each a list of points), as the task specifies, and the
// cluster number of each point.
fn kmeans_pp(k int, points []Point, mut rand Minstd) ([][]Point, []int) {
	n := points.len
	// k-means++ initialisation.
	mut centers := []Point{}
	centers << points[rand.intn(n)].clone()
	for centers.len < k {
		mut weights := []f64{len: n}
		mut total := 0.0
		for i, p in points {
			mut best := math.inf(1)
			for c in centers {
				best = math.min(best, dist2(p, c))
			}
			weights[i] = best
			total += best
		}
		mut pick := rand.f64() * total
		mut chosen := n - 1
		for i, w in weights {
			pick -= w
			if pick <= 0.0 {
				chosen = i
				break
			}
		}
		centers << points[chosen].clone()
	}
	// Lloyd iterations until assignments stop changing.
	mut assign := []int{len: n, init: -1}
	for _ in 0 .. 300 {
		mut changed := false
		for i, p in points {
			mut best, mut bi := math.inf(1), 0
			for j, c in centers {
				d2 := dist2(p, c)
				if d2 < best {
					best, bi = d2, j
				}
			}
			if assign[i] != bi {
				assign[i] = bi
				changed = true
			}
		}
		if !changed {
			break
		}
		mut sums := [][]f64{len: k, init: []f64{len: points[0].len}}
		mut counts := []int{len: k}
		for i, p in points {
			counts[assign[i]]++
			for j, x in p {
				sums[assign[i]][j] += x
			}
		}
		for j in 0 .. k {
			if counts[j] > 0 {
				for t in 0 .. sums[j].len {
					centers[j][t] = sums[j][t] / f64(counts[j])
				}
			}
		}
	}
	mut clusters := [][]Point{len: k, init: []Point{}}
	for i, p in points {
		clusters[assign[i]] << p
	}
	return clusters, assign
}

// gen_points picks an origin in the box for each cluster and draws
// normally distributed points around it.
fn gen_points(mut rand Minstd) ([]Point, []Point, []int) {
	mut origins := []Point{}
	mut points := []Point{}
	mut assign := []int{}
	for i in 0 .. n_clusters {
		ox := rand.f64() * x_box
		oy := rand.f64() * y_box
		origins << Point([ox, oy])
		for _ in 0 .. n_points / n_clusters {
			x := to_grid(rand.gauss(ox))
			y := to_grid(rand.gauss(oy))
			points << Point([x, y])
			assign << i
		}
	}
	return origins, points, assign
}

fn write_ppm(points []Point, assign []int, name string, mut rand Minstd) ! {
	mut colors := [][]int{}
	for _ in 0 .. n_clusters {
		r := rand.intn(10)
		g := rand.intn(10)
		b := rand.intn(10)
		colors << [r, g, b]
	}
	// the cluster number of each pixel; the number after the last cluster is the white background
	colors << [9, 9, 9]
	mut image := []int{len: width * height, init: n_clusters}
	for i, p in points {
		x := int(math.floor(p[0])) + stdv
		y := int(math.floor(y_box - p[1])) + stdv
		if x >= 0 && x < width && y >= 0 && y < height {
			image[y * width + x] = assign[i]
		}
	}
	mut out := strings.new_builder(width * height * 6 + 20)
	out.write_string('P3\n${width} ${height}\n9\n')
	mut checksum := 0
	for i, c in image {
		for j, v in colors[c] {
			out.write_u8(`0` + u8(v))
			out.write_u8(if j == 2 && (i + 1) % width == 0 { `\n` } else { ` ` })
			checksum = (checksum * 31 + v) % 1000003
		}
	}
	os.write_file(name, out.str())!
	println('Wrote ${name}: ${width}x${height}, checksum ${checksum}')
}

fn main() {
	mut rand := Minstd{}
	origins, points, from := gen_points(mut rand)
	write_ppm(points, from, 'origin.ppm', mut rand)!
	println('\nData set origins:')
	println('    x      y')
	for o in origins {
		println('${o[0]:5.1f}  ${o[1]:5.1f}')
	}

	clusters, assign := kmeans_pp(n_clusters, points, mut rand)

	println('\nCluster centroids, mean distance from centroid, number of points:')
	println('    x      y  distance  points')
	for cl in clusters {
		mut cent := Point([0.0, 0.0])
		mut dist := 0.0
		if cl.len > 0 {
			for p in cl {
				cent[0] += p[0]
				cent[1] += p[1]
			}
			cent[0] /= f64(cl.len)
			cent[1] /= f64(cl.len)
			for p in cl {
				dist += math.sqrt(dist2(p, cent))
			}
			dist /= f64(cl.len)
		}
		println('${cent[0]:5.1f}  ${cent[1]:5.1f}  ${dist:8.1f}  ${cl.len:6}')
	}
	println('')
	write_ppm(points, assign, 'clusters.ppm', mut rand)!
}
