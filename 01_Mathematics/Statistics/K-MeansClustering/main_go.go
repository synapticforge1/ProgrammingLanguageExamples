// Rosetta Code: K-means++ clustering - https://rosettacode.org/wiki/K-means++_clustering
// Based on the Rosetta Code Go solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// Shared data (D29): the minstd generator (state starts at 1); a normal value is the sum of 12 uniform values minus 6, and each coordinate is rounded to 1/16, so no result depends on the last bits of a float64.
// Writes the plain-text PPM images origin.ppm and clusters.ppm (D84) with random colours and prints a checksum of each.
package main

import (
	"bufio"
	"fmt"
	"math"
	"os"
)

var state int64 = 1

func nextState() int64 {
	state = state * 48271 % 2147483647
	return state
}

func randFloat() float64 {
	return float64(nextState()) / 2147483647
}

func randInt(n int) int {
	return int(nextState() % int64(n))
}

func gauss(mean float64, stdv int) float64 {
	var total int64
	for i := 0; i < 12; i++ {
		total += nextState()
	}
	return mean + float64(stdv)*(float64(total)/2147483647-6)
}

func toGrid(v float64) float64 {
	return math.Floor(v*16+0.5) / 16
}

type r2 struct {
	x, y float64
}

type r2c struct {
	r2
	c int // cluster number
}

// kmpp implements K-means++, satisfying the basic task requirement
func kmpp(k int, data []r2c) {
	kMeans(data, kmppSeeds(k, data))
}

// kmppSeeds is the ++ part.
// It generates the initial means for the k-means algorithm.
func kmppSeeds(k int, data []r2c) []r2 {
	s := make([]r2, k)
	s[0] = data[randInt(len(data))].r2
	d2 := make([]float64, len(data))
	for i := 1; i < k; i++ {
		var sum float64
		for j, p := range data {
			_, dMin := nearest(p, s[:i])
			d2[j] = dMin * dMin
			sum += d2[j]
		}
		target := randFloat() * sum
		j := 0
		for sum = d2[0]; sum < target; sum += d2[j] {
			j++
		}
		s[i] = data[j].r2
	}
	return s
}

// nearest finds the nearest mean to a given point.
// return values are the index of the nearest mean, and the distance from
// the point to the mean.
func nearest(p r2c, mean []r2) (int, float64) {
	iMin := 0
	dMin := math.Hypot(p.x-mean[0].x, p.y-mean[0].y)
	for i := 1; i < len(mean); i++ {
		d := math.Hypot(p.x-mean[i].x, p.y-mean[i].y)
		if d < dMin {
			dMin = d
			iMin = i
		}
	}
	return iMin, dMin
}

// kMeans algorithm.  Lloyd's
func kMeans(data []r2c, mean []r2) {
	// initial assignment
	for i, p := range data {
		cMin, _ := nearest(p, mean)
		data[i].c = cMin
	}
	mLen := make([]int, len(mean))
	for {
		// update means
		for i := range mean {
			mean[i] = r2{}
			mLen[i] = 0
		}
		for _, p := range data {
			mean[p.c].x += p.x
			mean[p.c].y += p.y
			mLen[p.c]++
		}
		for i := range mean {
			if mLen[i] == 0 {
				continue // an empty cluster has no mean
			}
			inv := 1 / float64(mLen[i])
			mean[i].x *= inv
			mean[i].y *= inv
		}
		// make new assignments, count changes
		var changes int
		for i, p := range data {
			if cMin, _ := nearest(p, mean); cMin != p.c {
				changes++
				data[i].c = cMin
			}
		}
		if changes == 0 {
			return
		}
	}
}

// parameters for extra credit exercises
type ecParam struct {
	k          int
	nPoints    int
	xBox, yBox int
	stdv       int
}

// extra credit 1 and 2:
func main() {
	ec := &ecParam{6, 30000, 300, 200, 30}

	origin, data := genECData(ec)
	vis(ec, data, "origin.ppm")
	fmt.Println("\nData set origins:")
	fmt.Println("    x      y")
	for _, o := range origin {
		fmt.Printf("%5.1f  %5.1f\n", o.x, o.y)
	}

	kmpp(ec.k, data)

	fmt.Println(
		"\nCluster centroids, mean distance from centroid, number of points:")
	fmt.Println("    x      y  distance  points")
	cent := make([]r2, ec.k)
	cLen := make([]int, ec.k)
	inv := make([]float64, ec.k)
	for _, p := range data {
		cent[p.c].x += p.x
		cent[p.c].y += p.y
		cLen[p.c]++
	}
	for i, iLen := range cLen {
		if iLen > 0 {
			inv[i] = 1 / float64(iLen)
		}
		cent[i].x *= inv[i]
		cent[i].y *= inv[i]
	}
	dist := make([]float64, ec.k)
	for _, p := range data {
		dist[p.c] += math.Hypot(p.x-cent[p.c].x, p.y-cent[p.c].y)
	}
	for i, iLen := range cLen {
		fmt.Printf("%5.1f  %5.1f  %8.1f  %6d\n",
			cent[i].x, cent[i].y, dist[i]*inv[i], iLen)
	}
	fmt.Println()
	vis(ec, data, "clusters.ppm")
}

// genECData generates random data for extra credit tasks.
// k origin points are randomly selected in a bounding box.
// nPoints/k coordinates are then generated for each origin point.
// The x and y coordinates of the data are normally distributed
// with standard deviation stdv.  Thus data coordinates are not
// constrained to the origin box; they can range to +/- 6 stdv from it.
func genECData(ec *ecParam) (orig []r2, data []r2c) {
	orig = make([]r2, ec.k)
	data = make([]r2c, ec.nPoints)
	for i, n := 0, 0; i < ec.k; i++ {
		x := randFloat() * float64(ec.xBox)
		y := randFloat() * float64(ec.yBox)
		orig[i] = r2{x, y}
		for j := ec.nPoints / ec.k; j > 0; j-- {
			data[n].x = toGrid(gauss(x, ec.stdv))
			data[n].y = toGrid(gauss(y, ec.stdv))
			data[n].c = i
			n++
		}
	}
	return
}

// vis writes a .ppm for extra credit 2.
func vis(ec *ecParam, data []r2c, fn string) {
	colors := make([][3]int, ec.k)
	for i := range colors {
		colors[i] = [3]int{randInt(10), randInt(10), randInt(10)}
	}
	width := ec.xBox + 2*ec.stdv
	height := ec.yBox + 2*ec.stdv
	im := make([][3]int, width*height)
	for i := range im {
		im[i] = [3]int{9, 9, 9}
	}
	for _, p := range data {
		imx := int(math.Floor(p.x)) + ec.stdv
		imy := int(math.Floor(float64(ec.yBox)-p.y)) + ec.stdv
		if imx >= 0 && imx < width && imy >= 0 && imy < height {
			im[imy*width+imx] = colors[p.c]
		}
	}
	f, err := os.Create(fn)
	if err != nil {
		fmt.Println(err)
		return
	}
	w := bufio.NewWriter(f)
	fmt.Fprintf(w, "P3\n%d %d\n9\n", width, height)
	checksum := 0
	for i, c := range im {
		sep := byte(' ')
		if (i+1)%width == 0 {
			sep = '\n'
		}
		w.Write([]byte{'0' + byte(c[0]), ' ', '0' + byte(c[1]), ' ', '0' + byte(c[2]), sep})
		for _, v := range c {
			checksum = (checksum*31 + v) % 1000003
		}
	}
	if err = w.Flush(); err != nil {
		fmt.Println(err)
	}
	if err = f.Close(); err != nil {
		fmt.Println(err)
	}
	fmt.Printf("Wrote %s: %dx%d, checksum %d\n", fn, width, height, checksum)
}
