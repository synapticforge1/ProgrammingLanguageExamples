// Original benchmark from this collection (not a Rosetta Code task): Nsieve
// Transliterated from main_py.py (not a Rosetta Code task). See ATTRIBUTION.md.
import std::io;

fn void nsieve(int n)
{
	int count = 0;
	bool[] flags = mem::new_array(bool, n);
	defer free(flags);
	for (int i = 2; i < n; i++)
	{
		if (!flags[i])
		{
			count++;
			for (int j = i << 1; j < n; j += i) flags[j] = true;
		}
	}
	io::printfn("Primes up to %8d %8d", n, count);
}

fn void main(String[] args)
{
	int n = args.len > 1 ? args[1].to_int()!! : 4;
	for (int i = 0; i < 3; i++) nsieve(10000 << (n - i));
}
