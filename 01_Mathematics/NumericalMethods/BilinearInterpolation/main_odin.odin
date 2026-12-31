// Rosetta Code: Bilinear interpolation - https://rosettacode.org/wiki/Bilinear_interpolation
// Transliterated from main_py.py (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Shared data (D84): reads the 20x20 image rsc/test_image.ppm (plain-text PPM, made for this collection), scales it by 1.6, writes test_image_larger.ppm and prints a checksum of all output values.
// The new size, 32, is a power of two, so every interpolated value is exact in single and double precision and cutting it to an integer gives the same result everywhere.
package main

import "core:fmt"
import "core:os"
import "core:strconv"
import "core:strings"

Image :: struct {
	width, height: int,
	pixels:        [][3]int,
}

new_image :: proc(width, height: int) -> Image {
	return Image{width, height, make([][3]int, width * height)}
}

// A plain-text PPM: P3, width, height, 255, then r g b per pixel.
open_image :: proc(path: string) -> (image: Image, ok: bool) {
	data, err := os.read_entire_file(path, context.allocator)
	if err != nil {
		return
	}
	fields := strings.fields(string(data))
	width := strconv.parse_int(fields[1]) or_return
	height := strconv.parse_int(fields[2]) or_return
	image = new_image(width, height)
	for &rgb, p in image.pixels {
		for &v, i in rgb {
			v = strconv.parse_int(fields[4 + p * 3 + i]) or_return
		}
	}
	return image, true
}

get_pixel :: proc(image: Image, x, y: int) -> [3]int {
	return image.pixels[y * image.width + x]
}

put_pixel :: proc(image: Image, x, y: int, rgb: [3]int) {
	image.pixels[y * image.width + x] = rgb
}

save_image :: proc(image: Image, path: string) -> bool {
	b := strings.builder_make()
	defer strings.builder_destroy(&b)
	fmt.sbprintf(&b, "P3\n%d %d\n255\n", image.width, image.height)
	for rgb, p in image.pixels {
		end := "\n" if (p + 1) % image.width == 0 else " "
		fmt.sbprintf(&b, "%d %d %d%s", rgb[0], rgb[1], rgb[2], end)
	}
	return os.write_entire_file(path, transmute([]byte)strings.to_string(b)) == nil
}

checksum :: proc(image: Image) -> (total: int) {
	for rgb in image.pixels {
		for v in rgb {
			total = (total * 31 + v) % 1000003
		}
	}
	return
}

lerp :: proc(s, e, t: f64) -> f64 {
	return s + (e - s) * t
}

blerp :: proc(c00, c10, c01, c11: int, tx, ty: f64) -> f64 {
	return lerp(lerp(f64(c00), f64(c10), tx), lerp(f64(c01), f64(c11), tx), ty)
}

scale :: proc(image: Image, scale_x, scale_y: f64) -> Image {
	width, height := image.width, image.height
	new_width := int(f64(width) * scale_x)
	new_height := int(f64(height) * scale_y)
	larger := new_image(new_width, new_height)

	for x in 0 ..< new_width {
		for y in 0 ..< new_height {
			gx := f64(x) / f64(new_width) * f64(width - 1)
			gy := f64(y) / f64(new_height) * f64(height - 1)
			gxi := int(gx)
			gyi := int(gy)

			c00 := get_pixel(image, gxi, gyi)
			c10 := get_pixel(image, min(gxi + 1, width - 1), gyi)
			c01 := get_pixel(image, gxi, min(gyi + 1, height - 1))
			c11 := get_pixel(image, min(gxi + 1, width - 1), min(gyi + 1, height - 1))

			rgb: [3]int
			for i in 0 ..< 3 {
				rgb[i] = int(blerp(c00[i], c10[i], c01[i], c11[i], gx - f64(gxi), gy - f64(gyi)))
			}
			put_pixel(larger, x, y, rgb)
		}
	}
	return larger
}

main :: proc() {
	image, ok := open_image("rsc/test_image.ppm")
	if !ok {
		fmt.eprintln("cannot read rsc/test_image.ppm")
		os.exit(1)
	}
	image2 := scale(image, 1.6, 1.6)
	if !save_image(image2, "test_image_larger.ppm") {
		os.exit(1)
	}
	fmt.printf("Wrote test_image_larger.ppm: %dx%d, checksum %d\n", image2.width, image2.height, checksum(image2))
}
