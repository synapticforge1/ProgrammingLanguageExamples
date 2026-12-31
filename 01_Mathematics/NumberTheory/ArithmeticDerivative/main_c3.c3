// Rosetta Code: Arithmetic derivative - https://rosettacode.org/wiki/Arithmetic_derivative
// Transliterated from main_py.py (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std::io;

// writes the prime factors of n (ascending, with repeats) into f and returns how many
fn int prime_factors(ulong n, ulong[] f)
{
	int count = 0;
	if (n < 2) return 0;
	ulong[8] inc = { 4, 2, 4, 2, 4, 6, 2, 6 };
	while (n % 2 == 0)
	{
		f[count++] = 2;
		n /= 2;
	}
	while (n % 3 == 0)
	{
		f[count++] = 3;
		n /= 3;
	}
	while (n % 5 == 0)
	{
		f[count++] = 5;
		n /= 5;
	}
	ulong k = 7;
	int i = 0;
	while (k * k <= n)
	{
		if (n % k == 0)
		{
			f[count++] = k;
			n /= k;
		}
		else
		{
			k += inc[i];
			i = (i + 1) % 8;
		}
	}
	if (n > 1)
	{
		f[count++] = n;
	}
	return count;
}

fn double d_of(double n)
{
	if (n < 0) return -d_of(-n);
	if (n < 2) return 0;
	ulong[80] f;
	int length = 0;
	if (n < 1e19)
	{
		length = prime_factors((ulong)n, &f);
	}
	else
	{
		ulong g = (ulong)(n / 100);
		length = prime_factors(g, &f);
		f[length] = 2;
		f[length + 1] = 2;
		f[length + 2] = 5;
		f[length + 3] = 5;
		length += 4;
	}
	if (length == 1) return 1;
	if (length == 2) return (double)(f[0] + f[1]);
	double first = (double)f[0];
	double d = n / first;
	return d_of(d) * first + d;
}

fn void main()
{
	long[200] ad;
	for (int n = -99; n <= 100; n++)
	{
		ad[n + 99] = (long)d_of((double)n);
	}
	for (int n = 0; n < 200; n++)
	{
		io::printf("%4d ", ad[n]);
		if ((n + 1) % 10 == 0) io::printn("");
	}
	io::printn("");
	double pow = 1;
	for (int m = 1; m <= 20; m++)
	{
		pow *= 10;
		io::printfn("D(10^%2d) / 7 = %.0f", m, d_of(pow) / 7);
	}
}
