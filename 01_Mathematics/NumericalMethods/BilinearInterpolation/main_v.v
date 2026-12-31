// Rosetta Code: Bilinear interpolation - https://rosettacode.org/wiki/Bilinear_interpolation
// Transliterated from main_py.py (Rosetta Code has no V solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Shared data (D84): reads the 20x20 image rsc/test_image.ppm (plain-text PPM, made for this collection), scales it by 1.6, writes test_image_larger.ppm and prints a checksum of all output values.
// The new size, 32, is a power of two, so every interpolated value is exact in single and double precision and cutting it to an integer gives the same result everywhere.
import os

struct Image {
	width  int
	height int
mut:
	pixels [][]int
}

fn new_image(width int, height int) Image {
	return Image{
		width:  width
		height: height
		pixels: [][]int{len: width * height, init: []int{len: 3}}
	}
}

// A plain-text PPM: P3, width, height, 255, then r g b per pixel.
fn open_image(path string) !Image {
	values := os.read_file(path)!.fields()[1..].map(it.int())
	mut image := new_image(values[0], values[1])
	for i in 0 .. image.pixels.len {
		image.pixels[i] = values[3 + i * 3..6 + i * 3].clone()
	}
	return image
}

fn (image Image) get_pixel(x int, y int) []int {
	return image.pixels[y * image.width + x]
}

fn (mut image Image) put_pixel(x int, y int, rgb []int) {
	image.pixels[y * image.width + x] = rgb
}

fn (image Image) save(path string) ! {
	mut out := 'P3\n${image.width} ${image.height}\n255\n'
	for y in 0 .. image.height {
		row := image.pixels[y * image.width..(y + 1) * image.width]
		out += row.map('${it[0]} ${it[1]} ${it[2]}').join(' ') + '\n'
	}
	os.write_file(path, out)!
}

fn (image Image) checksum() int {
	mut total := 0
	for rgb in image.pixels {
		for v in rgb {
			total = (total * 31 + v) % 1000003
		}
	}
	return total
}

fn lerp(s f64, e f64, t f64) f64 {
	return s + (e - s) * t
}

fn blerp(c00 f64, c10 f64, c01 f64, c11 f64, tx f64, ty f64) f64 {
	return lerp(lerp(c00, c10, tx), lerp(c01, c11, tx), ty)
}

fn scale(image Image, scale_x f64, scale_y f64) Image {
	width, height := image.width, image.height
	new_width := int(f64(width) * scale_x)
	new_height := int(f64(height) * scale_y)
	mut larger := new_image(new_width, new_height)

	for x in 0 .. new_width {
		for y in 0 .. new_height {
			gx := f64(x) / f64(new_width) * f64(width - 1)
			gy := f64(y) / f64(new_height) * f64(height - 1)
			gxi := int(gx)
			gyi := int(gy)

			c00 := image.get_pixel(gxi, gyi)
			c10 := image.get_pixel(int_min(gxi + 1, width - 1), gyi)
			c01 := image.get_pixel(gxi, int_min(gyi + 1, height - 1))
			c11 := image.get_pixel(int_min(gxi + 1, width - 1), int_min(gyi + 1, height - 1))

			mut rgb := []int{len: 3}
			for i in 0 .. 3 {
				rgb[i] = int(blerp(f64(c00[i]), f64(c10[i]), f64(c01[i]), f64(c11[i]), gx - f64(gxi),
					gy - f64(gyi)))
			}
			larger.put_pixel(x, y, rgb)
		}
	}
	return larger
}

fn main() {
	image := open_image('rsc/test_image.ppm')!
	image2 := scale(image, 1.6, 1.6)
	image2.save('test_image_larger.ppm')!
	println('Wrote test_image_larger.ppm: ${image2.width}x${image2.height}, checksum ${image2.checksum()}')
}
