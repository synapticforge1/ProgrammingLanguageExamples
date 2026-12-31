// Rosetta Code: Bilinear interpolation - https://rosettacode.org/wiki/Bilinear_interpolation
// Transliterated from main_py.py (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Shared data (D84): reads the 20x20 image rsc/test_image.ppm (plain-text PPM, made for this collection), scales it by 1.6, writes test_image_larger.ppm and prints a checksum of all output values.
// The new size, 32, is a power of two, so every interpolated value is exact in single and double precision and cutting it to an integer gives the same result everywhere.
import std::io;
import std::io::file;
import std::math;

struct Image
{
	int width;
	int height;
	char[3][] pixels;
}

fn Image new_image(int width, int height)
{
	return { width, height, mem::new_array(char[3], (sz)width * height) };
}

// A plain-text PPM: P3, width, height, 255, then r g b per pixel.
fn Image? open_image(String path)
{
	String text = (String)file::load_temp(path)!;
	int[] values = mem::temp_array(int, text.len);
	int n = 0;
	foreach (line : text.tsplit("\n"))
	{
		foreach (field : line.trim().tsplit(" "))
		{
			if (field.len == 0 || field == "P3") continue;
			values[n++] = field.to_int()!;
		}
	}
	Image image = new_image(values[0], values[1]);
	foreach (p, &rgb : image.pixels)
	{
		for (int i = 0; i < 3; i++) (*rgb)[i] = (char)values[3 + p * 3 + i];
	}
	return image;
}

fn char[3] Image.get_pixel(&self, int x, int y) => self.pixels[y * self.width + x];

fn void Image.put_pixel(&self, int x, int y, char[3] rgb)
{
	self.pixels[y * self.width + x] = rgb;
}

fn void? Image.save(&self, String path)
{
	File f = file::open(path, "wb")!; // binary: keep LF line endings
	defer (void)f.close();
	io::fprintf(&f, "P3\n%d %d\n255\n", self.width, self.height)!;
	foreach (p, rgb : self.pixels)
	{
		String end = (p + 1) % self.width == 0 ? "\n" : " ";
		io::fprintf(&f, "%d %d %d%s", rgb[0], rgb[1], rgb[2], end)!;
	}
}

fn int Image.checksum(&self)
{
	int total = 0;
	foreach (rgb : self.pixels)
	{
		foreach (v : rgb) total = (total * 31 + v) % 1000003;
	}
	return total;
}

fn double lerp(double s, double e, double t) => s + (e - s) * t;

fn double blerp(double c00, double c10, double c01, double c11, double tx, double ty)
{
	return lerp(lerp(c00, c10, tx), lerp(c01, c11, tx), ty);
}

fn Image scale(Image* image, double scale_x, double scale_y)
{
	int width = image.width;
	int height = image.height;
	int new_width = (int)(width * scale_x);
	int new_height = (int)(height * scale_y);
	Image larger = new_image(new_width, new_height);

	for (int x = 0; x < new_width; x++)
	{
		for (int y = 0; y < new_height; y++)
		{
			double gx = (double)x / new_width * (double)(width - 1);
			double gy = (double)y / new_height * (double)(height - 1);
			int gxi = (int)gx;
			int gyi = (int)gy;

			char[3] c00 = image.get_pixel(gxi, gyi);
			char[3] c10 = image.get_pixel(math::min(gxi + 1, width - 1), gyi);
			char[3] c01 = image.get_pixel(gxi, math::min(gyi + 1, height - 1));
			char[3] c11 = image.get_pixel(math::min(gxi + 1, width - 1), math::min(gyi + 1, height - 1));

			char[3] rgb;
			for (int i = 0; i < 3; i++)
			{
				rgb[i] = (char)(int)blerp(c00[i], c10[i], c01[i], c11[i], gx - gxi, gy - gyi);
			}
			larger.put_pixel(x, y, rgb);
		}
	}
	return larger;
}

fn int main()
{
	Image image = open_image("rsc/test_image.ppm")!!;
	Image image2 = scale(&image, 1.6, 1.6);
	image2.save("test_image_larger.ppm")!!;
	io::printfn("Wrote test_image_larger.ppm: %dx%d, checksum %d", image2.width, image2.height, image2.checksum());
	return 0;
}
