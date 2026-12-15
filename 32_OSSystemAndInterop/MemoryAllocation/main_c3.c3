// Rosetta Code: Memory allocation - https://rosettacode.org/wiki/Memory_allocation
// Transliterated from main_c.c (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std::io;

fn int sum(int[] a)
{
	int s = 0;
	foreach (x : a) { s += x; }
	return s;
}

fn void main()
{
	int[] ints = mem::new_array(int, 10); // heap
	foreach (i, &x : ints) { *x = (int)(i * i); }
	io::printfn("heap: 10 ints filled with i*i, sum = %d", sum(ints));

	int[] bigger = mem::new_array(int, 11); // grow: allocate, copy, free the old block
	bigger[:10] = ints[:10];
	mem::free(ints);
	ints = bigger;
	ints[10] = 100;
	io::printfn("heap: grown to 11 ints, last = %d, sum = %d", ints[10], sum(ints));

	int[] zeroed = mem::new_array(int, 10); // new_array zeroes
	io::printfn("heap: zeroed 10 ints, sum = %d", sum(zeroed));

	int[10] onstack; // stack
	foreach (i, &x : onstack) { *x = (int)(i * 3); }
	io::printfn("stack: 10 ints filled with i*3, sum = %d", sum(&onstack));

	mem::free(ints);
	mem::free(zeroed);
	io::printn("released");
}
