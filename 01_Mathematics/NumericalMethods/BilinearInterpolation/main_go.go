// Rosetta Code: Bilinear interpolation - https://rosettacode.org/wiki/Bilinear_interpolation
// Adapted from the Rosetta Code Go solution (GFDL 1.3), updated for the shared test data: no golang.org/x/image (its second method is left out), 8-bit colour values, and the sampling position of main_py.py. See ATTRIBUTION.md.
// Shared data (D84): reads the 20x20 image rsc/test_image.ppm (plain-text PPM, made for this collection), scales it by 1.6, writes test_image_larger.ppm and prints a checksum of all output values.
// The new size, 32, is a power of two, so every interpolated value is exact in single and double precision and cutting it to an integer gives the same result everywhere.
package main

import (
	"bufio"
	"fmt"
	"image"
	"image/color"
	"image/draw"
	"log"
	"math"
	"os"
)

func scale(dst draw.Image, src image.Image) {
	sr := src.Bounds()
	dr := dst.Bounds()
	mx := float64(sr.Dx()-1) / float64(dr.Dx())
	my := float64(sr.Dy()-1) / float64(dr.Dy())
	for x := dr.Min.X; x < dr.Max.X; x++ {
		for y := dr.Min.Y; y < dr.Max.Y; y++ {
			gx, tx := math.Modf(float64(x-dr.Min.X) * mx)
			gy, ty := math.Modf(float64(y-dr.Min.Y) * my)
			srcX, srcY := int(gx), int(gy)
			if srcX > sr.Dx()-2 {
				srcX, tx = sr.Dx()-2, 1
			}
			if srcY > sr.Dy()-2 {
				srcY, ty = sr.Dy()-2, 1
			}
			srcX, srcY = srcX+sr.Min.X, srcY+sr.Min.Y
			r00, g00, b00, a00 := rgba8(src.At(srcX, srcY))
			r10, g10, b10, a10 := rgba8(src.At(srcX+1, srcY))
			r01, g01, b01, a01 := rgba8(src.At(srcX, srcY+1))
			r11, g11, b11, a11 := rgba8(src.At(srcX+1, srcY+1))
			result := color.RGBA{
				R: blerp(r00, r10, r01, r11, tx, ty),
				G: blerp(g00, g10, g01, g11, tx, ty),
				B: blerp(b00, b10, b01, b11, tx, ty),
				A: blerp(a00, a10, a01, a11, tx, ty),
			}
			dst.Set(x, y, result)
		}
	}
}

// RGBA() gives 16-bit values; the high byte is the 8-bit value of the image.
func rgba8(c color.Color) (r, g, b, a uint32) {
	r, g, b, a = c.RGBA()
	return r >> 8, g >> 8, b >> 8, a >> 8
}

func lerp(s, e, t float64) float64 { return s + (e-s)*t }
func blerp(c00, c10, c01, c11 uint32, tx, ty float64) uint8 {
	return uint8(lerp(
		lerp(float64(c00), float64(c10), tx),
		lerp(float64(c01), float64(c11), tx),
		ty,
	))
}

func main() {
	src, err := readImage("rsc/test_image.ppm")
	if err != nil {
		log.Fatal(err)
	}
	sr := src.Bounds()
	dr := image.Rect(0, 0, sr.Dx()*16/10, sr.Dy()*16/10)
	dst := image.NewRGBA(dr)

	scale(dst, src)
	err = writePPM(dst, "test_image_larger.ppm")
	if err != nil {
		log.Fatal(err)
	}
	fmt.Printf("Wrote test_image_larger.ppm: %dx%d, checksum %d\n", dr.Dx(), dr.Dy(), checksum(dst))
}

// readImage reads a plain-text PPM: P3, width, height, 255, then r g b per pixel.
func readImage(filename string) (image.Image, error) {
	f, err := os.Open(filename)
	if err != nil {
		return nil, err
	}
	defer f.Close() // nolint: errcheck
	in := bufio.NewReader(f)
	var magic string
	var w, h, max int
	if _, err := fmt.Fscan(in, &magic, &w, &h, &max); err != nil {
		return nil, err
	}
	m := image.NewRGBA(image.Rect(0, 0, w, h))
	for y := 0; y < h; y++ {
		for x := 0; x < w; x++ {
			var r, g, b uint8
			if _, err := fmt.Fscan(in, &r, &g, &b); err != nil {
				return nil, err
			}
			m.Set(x, y, color.RGBA{r, g, b, 255})
		}
	}
	return m, nil
}

func writePPM(m image.Image, filename string) error {
	f, err := os.Create(filename)
	if err != nil {
		return err
	}
	out := bufio.NewWriter(f)
	b := m.Bounds()
	fmt.Fprintf(out, "P3\n%d %d\n255\n", b.Dx(), b.Dy())
	for y := b.Min.Y; y < b.Max.Y; y++ {
		for x := b.Min.X; x < b.Max.X; x++ {
			if x > b.Min.X {
				out.WriteByte(' ')
			}
			r, g, b, _ := rgba8(m.At(x, y))
			fmt.Fprintf(out, "%d %d %d", r, g, b)
		}
		out.WriteByte('\n')
	}
	err = out.Flush()
	if cerr := f.Close(); err == nil {
		err = cerr
	}
	return err
}

func checksum(m image.Image) uint32 {
	var total uint32
	b := m.Bounds()
	for y := b.Min.Y; y < b.Max.Y; y++ {
		for x := b.Min.X; x < b.Max.X; x++ {
			r, g, b, _ := rgba8(m.At(x, y))
			for _, v := range []uint32{r, g, b} {
				total = (total*31 + v) % 1000003
			}
		}
	}
	return total
}
