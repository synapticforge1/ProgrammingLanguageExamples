// Rosetta Code: Verify distribution uniformity/Naive - https://rosettacode.org/wiki/Verify_distribution_uniformity/Naive
// Transliterated from main_c.c (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Shared data (D29): the five-sided dice come from the minstd generator (state starts at 1, state = state * 48271 mod 2147483647, face = 1 + the whole part of state * 5 / 2147483647), one state for both runs.
import std::io;
import std::math;

const long M = 2147483647;
long state = 1;

alias Generator = fn int();

fn int dice5()
{
	state = state * 48271 % M;
	return (int)(state * 5 / M) + 1;
}

// Assumes gen() returns a value from 1 to bins.len; tolerance is in percent.
fn bool check(Generator gen, int[] bins, int count, double tolerance)
{
	for (int i = 0; i < count; i++) bins[gen() - 1]++;

	int expected = count / (int)bins.len;
	int max_error = (int)(expected * tolerance / 100.0);
	io::printfn("Repetitions = %d, Expected = %d", count, expected);
	io::printfn("Tolerance = %.1f%%, Max Error = %d\n", tolerance, max_error);
	io::printn("Integer   Occurrences   Error  Acceptable");
	bool flat = true;
	foreach (i, v : bins)
	{
		int error = math::abs(v - expected);
		bool ok = error <= max_error;
		if (!ok) flat = false;
		io::printfn("  %d        %5d      %5d     %s", i + 1, v, error, ok ? "Yes" : "No");
	}
	return flat;
}

fn int main()
{
	int[5] bins;
	bool flat = check(&dice5, &bins, 1_000_000, 0.5);
	io::printfn("\nAcceptable overall: %s", flat ? "Yes" : "No");
	io::printn();
	bins = {};
	flat = check(&dice5, &bins, 100_000, 0.5);
	io::printfn("\nAcceptable overall: %s", flat ? "Yes" : "No");
	return 0;
}
