// Rosetta Code: Combinations - https://rosettacode.org/wiki/Combinations
// Transliterated from main_c.c (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std::io;

/* Type marker stick: using bits to indicate what's chosen. */
fn void comb(int pool, int need, ulong chosen, int at)
{
	if (pool < need + at) return; /* not enough bits left */

	if (!need)
	{
		bool first = true;
		for (int i = 0; i < pool; i++)
		{
			if (chosen & (1UL << i))
			{
				if (first) { io::printf("%d", i); } else { io::printf(" %d", i); }
				first = false;
			}
		}
		io::printn();
		return;
	}
	/* if we choose the current item, "or" (|) the bit to mark it so. */
	comb(pool, need - 1, chosen | (1UL << at), at + 1);
	comb(pool, need, chosen, at + 1);  /* or don't choose it, go to next */
}

fn void main()
{
	comb(5, 3, 0, 0);
}
