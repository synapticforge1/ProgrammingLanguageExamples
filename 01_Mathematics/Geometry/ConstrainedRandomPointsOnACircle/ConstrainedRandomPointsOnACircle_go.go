package main

import (
	"image"
	"image/color"
	"image/draw"
	"image/png"
	"math"
	"math/rand"
	"os"
	"os/exec"
	"time"
)

func main() {
	points := make([]image.Point, 0, 404)
	for y := -15; y <= 15; y++ {
		for x := -15; x <= 15 && len(points) < 404; x++ {
			c := math.Sqrt(float64(x*x + y*y))
			if 10 <= c && c <= 15 {
				points = append(points, image.Point{X: x, Y: y})
			}
		}
	}

	bm := image.NewRGBA(image.Rect(0, 0, 600, 600))
	magenta := color.RGBA{R: 255, A: 255}
	brush := &image.Uniform{C: magenta}
	rand.Seed(time.Now().UnixNano())

	for count := 0; count < 100; count++ {
		p := points[rand.Intn(len(points))]
		draw.Draw(bm, image.Rect(290+19*p.X, 290+19*p.Y, 300+19*p.X, 300+19*p.Y), brush, image.Point{}, draw.Over)
	}

	filename := "Constrained Random Circl_go.png"
	file, _ := os.Create(filename)
	defer file.Close()
	png.Encode(file, bm)

	exec.Command("open", filename).Start()
}
