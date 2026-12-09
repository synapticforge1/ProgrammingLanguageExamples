package main

import (
	"fmt"
	"image"
	"image/color"
	"image/jpeg"
	"os"
)

func lerp(s, e, t float32) float32 {
	return s + (e-s)*t
}

func blerp(c00, c10, c01, c11 color.Color, tx, ty float32) color.Color {
	r00, g00, b00, a00 := c00.RGBA()
	r10, g10, b10, a10 := c10.RGBA()
	r01, g01, b01, a01 := c01.RGBA()
	r11, g11, b11, a11 := c11.RGBA()

	r := lerp(lerp(float32(r00), float32(r10), tx), lerp(float32(r01), float32(r11), tx), ty)
	g := lerp(lerp(float32(g00), float32(g10), tx), lerp(float32(g01), float32(g11), tx), ty)
	b := lerp(lerp(float32(b00), float32(b10), tx), lerp(float32(b01), float32(b11), tx), ty)
	a := lerp(lerp(float32(a00), float32(a10), tx), lerp(float32(a01), float32(a11), tx), ty)

	return color.RGBA{uint8(r / 256), uint8(g / 256), uint8(b / 256), uint8(a / 256)}
}

func scale(src image.Image, scaleX, scaleY float32) image.Image {
	srcBounds := src.Bounds()
	newWidth := int(float32(srcBounds.Dx()) * scaleX)
	newHeight := int(float32(srcBounds.Dy()) * scaleY)
	newImage := image.NewRGBA(image.Rect(0, 0, newWidth, newHeight))

	for x := 0; x < newWidth; x++ {
		for y := 0; y < newHeight; y++ {
			gx := float32(x) / float32(newWidth) * float32(srcBounds.Dx()-1)
			gy := float32(y) / float32(newHeight) * float32(srcBounds.Dy()-1)
			gxi := int(gx)
			gyi := int(gy)

			c00 := src.At(gxi, gyi)
			c10 := src.At(gxi+1, gyi)
			c01 := src.At(gxi, gyi+1)
			c11 := src.At(gxi+1, gyi+1)

			rgb := blerp(c00, c10, c01, c11, gx-float32(gxi), gy-float32(gyi))
			newImage.Set(x, y, rgb)
		}
	}

	return newImage
}

func main() {
	file, err := os.Open("Lenna100.jpg")
	if err != nil {
		fmt.Println("Could not open the source file:", err)
		return
	}
	defer file.Close()

	img, _, err := image.Decode(file)
	if err != nil {
		fmt.Println("Could not decode the source file:", err)
		return
	}

	result := scale(img, 1.6, 1.6)

	outFile, err := os.Create("Lenna100_larger.jpg")
	if err != nil {
		fmt.Println("Could not create the output file:", err)
		return
	}
	defer outFile.Close()

	err = jpeg.Encode(outFile, result, nil)
	if err != nil {
		fmt.Println("Could not save the output file:", err)
		return
	}
}
