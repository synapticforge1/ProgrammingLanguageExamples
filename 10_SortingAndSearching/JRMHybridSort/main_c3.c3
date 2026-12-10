// Original benchmark from this collection (not a Rosetta Code task): JRMHybridSort
// Transliterated from main_c.c.
// The "NumPy engine" is replaced by: structure scan + hand-written base-256 LSD radix sort
// (dense non-negative range) or the C3 standard library mergesort otherwise (its quicksort is quadratic on equal keys).
module main;
import std::io;
import std::sort;
import std::time;

fn void builtin_sort(int[] a, int n)
{
	mergesort(a[:n]);
}

fn void radix_sort(int[] a, int n, int mx)
{
	int[] tmp = mem::new_array(int, n);
	defer mem::free(tmp);
	int[] src = a;
	int[] dst = tmp;
	for (int shift = 0; shift < 32 && (mx >> shift) > 0; shift += 8)
	{
		usz[257] cnt;
		for (int i = 0; i < n; i++) cnt[((src[i] >> shift) & 255) + 1]++;
		for (int i = 0; i < 256; i++) cnt[i + 1] += cnt[i];
		for (int i = 0; i < n; i++)
		{
			int k = (src[i] >> shift) & 255;
			dst[cnt[k]] = src[i];
			cnt[k]++;
		}
		int[] t = src;
		src = dst;
		dst = t;
	}
	if (src.ptr != a.ptr) a[:n] = src[:n];
}

fn void engine_sort(int[] a, int n)
{
	bool is_sorted = true;
	bool is_rev = true;
	int mn = a[0];
	int mx = a[0];
	for (int i = 1; i < n; i++)
	{
		if (a[i] < a[i - 1]) is_sorted = false;
		if (a[i] > a[i - 1]) is_rev = false;
		if (a[i] < mn) mn = a[i];
		if (a[i] > mx) mx = a[i];
	}
	if (is_sorted) return;
	if (is_rev)
	{
		int j = n - 1;
		for (int i = 0; i < j; i++, j--)
		{
			int t = a[i];
			a[i] = a[j];
			a[j] = t;
		}
		return;
	}
	if ((long)mx - mn < (long)n * 5 && mn >= 0)
	{
		radix_sort(a, n, mx);
	}
	else
	{
		builtin_sort(a, n);
	}
}

fn void hybrid_sort(int[] a, int n)
{
	if (n < 10000)
	{
		builtin_sort(a, n);
		return;
	}
	int f = a[0];
	int m = a[n / 2];
	int l = a[n - 1];
	bool structured = (f <= m && m <= l) || (f >= m && m >= l);
	if (structured)
	{
		builtin_sort(a, n);
	}
	else
	{
		engine_sort(a, n);
	}
}

// Park-Miller "minstd": state starts at 1 for each size.
ulong seed;
fn uint minstd()
{
	seed = seed * 48271 % 2147483647;
	return (uint)seed;
}

fn void make_data(int scene, int size, int[] d)
{
	seed = 1;
	for (int i = 0; i < size; i++)
	{
		if (scene == 0)
		{
			d[i] = 1;
		}
		else if (scene == 1)
		{
			d[i] = i;
		}
		else if (scene == 2)
		{
			d[i] = (int)(minstd() % (uint)(size + 1));
		}
		else
		{
			d[i] = size - i;
		}
	}
}

fn int main()
{
	int[4] sizes = { 1000, 10000, 100000, 1000000 };
	String[4] scenes = { "ones", "ascending", "random", "descending" };
	String[3] names = { "mergesort_builtin", "RADIX_ENGINE", "C3_HYBRID" };
	io::eprintf("%-20s", "Algorithm");
	foreach (s : sizes) io::eprintf(" %-10d", s);
	io::eprintn("");
	int[] d = mem::new_array(int, 1000000);
	int[][4] first;  // the first algorithm's result for each size
	foreach (s, n : sizes) first[s] = mem::new_array(int, n);
	for (int sc = 0; sc < 4; sc++)
	{
		io::eprintfn("\n--- Data: %s ---", scenes[sc]);
		bool[4] agree = { true, true, true, true };  // every result so far sorted and equal to the first
		for (int al = 0; al < 3; al++)
		{
			io::eprintf("%-20s", names[al]);
			for (int s = 0; s < 4; s++)
			{
				int n = sizes[s];
				make_data(sc, n, d);
				long sum = 0;
				for (int i = 0; i < n; i++) sum += d[i];
				Clock t0 = clock::now();
				if (al == 0)
				{
					builtin_sort(d, n);
				}
				else if (al == 1)
				{
					engine_sort(d, n);
				}
				else
				{
					hybrid_sort(d, n);
				}
				NanoDuration el = t0.to_now();
				long sum2 = 0;
				for (int i = 0; i < n; i++)
				{
					sum2 += d[i];
					if (i > 0 && d[i] < d[i - 1]) agree[s] = false;
				}
				if (sum != sum2) agree[s] = false;
				if (al == 0)
				{
					first[s][:n] = d[:n];
				}
				else if (first[s][:n] != d[:n])
				{
					agree[s] = false;
				}
				io::eprintf("%-11.4f", (double)(long)el / 1e9);
			}
			io::eprintn("");
		}
		for (int s = 0; s < 4; s++)
		{
			int n = sizes[s];
			if (!agree[s])
			{
				io::printfn("MISMATCH in %s %d", scenes[sc], n);
				return 1;
			}
			long sum = 0;
			for (int i = 0; i < n; i++) sum += first[s][i];
			io::printfn("%-10s %7d: sorted, sum %d, min %d, max %d", scenes[sc], n, sum, first[s][0], first[s][n - 1]);
		}
	}
	io::printn("All sorts agree.");
	return 0;
}
