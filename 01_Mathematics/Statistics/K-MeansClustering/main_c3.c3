// Rosetta Code: K-means++ clustering - https://rosettacode.org/wiki/K-means++_clustering
// Transliterated from main_go.go (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Shared data (D29): the minstd generator (state starts at 1); a normal value is the sum of 12 uniform values minus 6, and each coordinate is rounded to 1/16, so no result depends on the last bits of a double.
// Writes the plain-text PPM images origin.ppm and clusters.ppm (D84) and prints a checksum of each.
module main;
import std::io, std::io::file, std::math;

const int K = 6;
const int N_POINTS = 30000;
const int X_BOX = 300;
const int Y_BOX = 200;
const int STDV = 30;
const int WIDTH = X_BOX + 2 * STDV;
const int HEIGHT = Y_BOX + 2 * STDV;

long state = 1;

fn long next_state()
{
	state = state * 48271 % 2147483647;
	return state;
}

fn double rand_float() => next_state() / 2147483647.0;

fn int rand_int(int n) => (int)(next_state() % n);

fn double gauss(double mean, int stdv)
{
	long total;
	for (int i = 0; i < 12; i++) total += next_state();
	return mean + stdv * (total / 2147483647.0 - 6);
}

fn double to_grid(double v) => math::floor(v * 16 + 0.5) / 16;

struct Vec2
{
	double x;
	double y;
}

struct DataPoint
{
	inline Vec2 p;
	int c; // cluster number
}

fn double distance(Vec2 a, Vec2 b)
{
	double x = a.x - b.x;
	double y = a.y - b.y;
	return math::sqrt(x * x + y * y);
}

<* The index of the nearest mean to a given point; d_min receives the distance to it. *>
fn int nearest(Vec2 p, Vec2[] mean, double* d_min)
{
	int i_min = 0;
	*d_min = distance(p, mean[0]);
	for (int i = 1; i < mean.len; i++)
	{
		double d = distance(p, mean[i]);
		if (d < *d_min)
		{
			*d_min = d;
			i_min = i;
		}
	}
	return i_min;
}

<* The ++ part: generates the initial means for the k-means algorithm. *>
fn void kmpp_seeds(Vec2[] s, DataPoint[] data)
{
	s[0] = data[rand_int((int)data.len)].p;
	double[] d2 = mem::new_array(double, data.len);
	defer mem::free(d2);
	for (int i = 1; i < s.len; i++)
	{
		double sum = 0;
		foreach (n, p : data)
		{
			double d_min;
			nearest(p.p, s[:i], &d_min);
			d2[n] = d_min * d_min;
			sum += d2[n];
		}
		double target = rand_float() * sum;
		int j = 0;
		for (sum = d2[0]; sum < target; sum += d2[j]) j++;
		s[i] = data[j].p;
	}
}

<* The mean and the number of points of each cluster; an empty cluster keeps the mean 0, 0. *>
fn void centroids(Vec2[] mean, int[] len, DataPoint[] data)
{
	foreach (&m : mean) *m = {};
	foreach (&n : len) *n = 0;
	foreach (p : data)
	{
		mean[p.c].x += p.x;
		mean[p.c].y += p.y;
		len[p.c]++;
	}
	foreach (i, &m : mean)
	{
		if (len[i] == 0) continue;
		m.x /= len[i];
		m.y /= len[i];
	}
}

<* Lloyd's algorithm; mean holds the seeds at the start and the centroids at the end. *>
fn void k_means(DataPoint[] data, Vec2[] mean, int[] len)
{
	double d;
	foreach (&p : data) p.c = nearest(p.p, mean, &d);
	while (true)
	{
		centroids(mean, len, data);
		int changes = 0;
		foreach (&p : data)
		{
			int c_min = nearest(p.p, mean, &d);
			if (c_min != p.c)
			{
				changes++;
				p.c = c_min;
			}
		}
		if (changes == 0) return;
	}
}

<* k origin points are picked in a box; the data are normally distributed around them. *>
fn void gen_ec_data(Vec2[] orig, DataPoint[] data)
{
	int n = 0;
	foreach (i, &o : orig)
	{
		o.x = rand_float() * X_BOX;
		o.y = rand_float() * Y_BOX;
		for (int j = N_POINTS / K; j > 0; j--)
		{
			data[n].x = to_grid(gauss(o.x, STDV));
			data[n].y = to_grid(gauss(o.y, STDV));
			data[n].c = (int)i;
			n++;
		}
	}
}

int[3][WIDTH * HEIGHT] im;

fn void? vis(DataPoint[] data, String name)
{
	int[3][K] colors;
	foreach (&c : colors)
	{
		foreach (&v : *c) *v = rand_int(10);
	}
	foreach (&c : im) *c = { 9, 9, 9 };
	foreach (p : data)
	{
		int imx = (int)math::floor(p.x) + STDV;
		int imy = (int)math::floor(Y_BOX - p.y) + STDV;
		if (imx >= 0 && imx < WIDTH && imy >= 0 && imy < HEIGHT) im[imy * WIDTH + imx] = colors[p.c];
	}
	// Every colour value has one digit, so each takes two bytes in the file.
	char[] text = mem::new_array(char, WIDTH * HEIGHT * 6);
	defer mem::free(text);
	int checksum = 0;
	foreach (i, c : im)
	{
		foreach (j, v : c)
		{
			text[i * 6 + j * 2] = (char)('0' + v);
			text[i * 6 + j * 2 + 1] = j == 2 && (i + 1) % WIDTH == 0 ? '\n' : ' ';
			checksum = (checksum * 31 + v) % 1000003;
		}
	}
	File f = file::open(name, "wb")!;
	defer (void)f.close();
	io::fprintf(&f, "P3\n%d %d\n9\n", WIDTH, HEIGHT)!;
	f.write(text)!;
	io::printfn("Wrote %s: %dx%d, checksum %d", name, WIDTH, HEIGHT, checksum);
}

fn void main()
{
	Vec2[K] origin;
	DataPoint[] data = mem::new_array(DataPoint, N_POINTS);
	defer mem::free(data);
	gen_ec_data(&origin, data);
	vis(data, "origin.ppm")!!;
	io::printn("\nData set origins:\n    x      y");
	foreach (o : origin) io::printfn("%5.1f  %5.1f", o.x, o.y);

	// K-means++
	Vec2[K] cent;
	int[K] len;
	kmpp_seeds(&cent, data);
	k_means(data, &cent, &len);

	io::printn("\nCluster centroids, mean distance from centroid, number of points:");
	io::printn("    x      y  distance  points");
	double[K] dist;
	foreach (p : data) dist[p.c] += distance(p.p, cent[p.c]);
	foreach (i, c : cent)
	{
		double mean = len[i] ? dist[i] / len[i] : 0.0;
		io::printfn("%5.1f  %5.1f  %8.1f  %6d", c.x, c.y, mean, len[i]);
	}
	io::printn();
	vis(data, "clusters.ppm")!!;
}
