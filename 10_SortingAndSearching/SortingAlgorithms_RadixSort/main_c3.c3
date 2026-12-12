// Rosetta Code: Sorting algorithms/Radix sort - https://rosettacode.org/wiki/Sorting_algorithms/Radix_sort
// Transliterated from main_c.c (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
module radix;
import std::io;

// sort unsigned ints by binary MSD radix partitioning
fn void rad_sort_u(uint[] a, uint bit)
{
	if (!bit || a.len < 2) return;
	usz ll = 0;
	usz rr = a.len - 1;
	while (true)
	{
		while (ll < rr && !(a[ll] & bit)) ll++;
		while (ll < rr && (a[rr] & bit)) rr--;
		if (ll >= rr) break;
		uint t = a[ll];
		a[ll] = a[rr];
		a[rr] = t;
	}
	if (!(bit & a[ll]) && ll < a.len) ll++;
	bit >>= 1;
	rad_sort_u(a[:ll], bit);
	rad_sort_u(a[ll..], bit);
}

// sort signed ints: flip highest bit, sort as unsigned, flip back
fn void radix_sort(int[] a)
{
	uint[] x = (uint[])a;
	foreach (&v : x) *v ^= 0x80000000;
	rad_sort_u(x, 0x80000000);
	foreach (&v : x) *v ^= 0x80000000;
}

fn void show(int[] a)
{
	foreach (i, v : a)
	{
		if (i > 0) io::print(" ");
		io::print(v);
	}
	io::printn("");
}

fn void main()
{
	int[10] x = { 4, 65, 2, -31, 0, 99, 2, 83, 782, 1 };
	show(&x);
	radix_sort(&x);
	show(&x);
}
