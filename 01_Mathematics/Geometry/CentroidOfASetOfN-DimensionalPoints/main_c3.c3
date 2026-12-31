// Rosetta Code: Centroid of a set of N-dimensional points - https://rosettacode.org/wiki/Centroid_of_a_set_of_N-dimensional_points
// Transliterated from main_py.py (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
module main;
import std::io;
import std::math;

// pts holds n points of d values each, one after the other
fn void centroid(double[] pts, int n, int d, double[] ctr)
{
	for (int j = 0; j < d; j++)
	{
		double s = 0.0;
		for (int i = 0; i < n; i++)
		{
			s += pts[i * d + j];
		}
		ctr[j] = s / (double)n;
	}
}

// C3's %s of a double does not print the shortest round-trip form, so find the fewest decimals p for which
// round(x * 10^p) / 10^p is x again (the division is exact to the last bit); ".0" on a whole number, like Python's repr
fn void fmt(double x)
{
	if (x < 0.0)
	{
		io::print("-");
		x = -x;
	}
	double m = 1.0;
	for (int p = 0; p <= 15; p++)
	{
		double k = math::round(x * m);
		if (k / m == x)
		{
			long ki = (long)k;
			long mi = (long)m;
			io::printf("%d.", ki / mi);
			if (p == 0)
			{
				io::print("0");
				return;
			}
			long f = ki % mi;
			long q = mi / 10;
			while (q > 0)
			{
				io::printf("%d", (f / q) % 10);
				q /= 10;
			}
			return;
		}
		m *= 10.0;
	}
}

fn void braces(double[] v, int off, int d)
{
	io::print("{");
	for (int j = 0; j < d; j++)
	{
		if (j > 0) io::print(", ");
		fmt(v[off + j]);
	}
	io::print("}");
}

fn void show(double[] pts, int n, int d)
{
	double[5] ctr;
	centroid(pts, n, d, &ctr);
	io::print("{");
	for (int i = 0; i < n; i++)
	{
		if (i > 0) io::print(", ");
		braces(pts, i * d, d);
	}
	io::print("} => Centroid: ");
	braces(&ctr, 0, d);
	io::print("\n");
}

fn void main()
{
	double[*] s1 = { 1, 2, 3 };
	double[*] s2 = { 8, 2, 0, 0 };
	double[*] s3 = { 5, 5, 0, 10, 10, 0 };
	double[*] s4 = { 1, 3.1, 6.5, -2, -5, 3.4, -7, -4, 9, 2, 0, 3 };
	double[*] s5 = { 0, 0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0 };
	show(&s1, 3, 1);
	show(&s2, 2, 2);
	show(&s3, 2, 3);
	show(&s4, 4, 3);
	show(&s5, 4, 5);
}
