// Rosetta Code: Statistics/Normal distribution - https://rosettacode.org/wiki/Statistics/Normal_distribution
// Transliterated from main_py.py (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Shared data (D29): uniform values u = state / 2147483647 from the minstd generator (state starts at 1, state = state * 48271 mod 2147483647).
// Box-Muller: each pair u1, u2 gives mean + r * cos(2 pi u2), then mean + r * sin(2 pi u2), with r = stddev * sqrt(-2 ln u1).
// Nine decimals (D74): later ones depend on the order of the additions and on the math library.
// Native support: none in std::math::random (its values are uniform).
import std::io;
import std::math;

const int SIZE = 100000;
const int BIN_COUNT = 50;

ulong state = 1;
double[SIZE] data;

<* the next uniform value, never 0 *>
fn double uniform()
{
	state = state * 48271 % 2147483647;
	return (double)state / 2147483647.0;
}

fn void normal_values(double[] values, double mean, double stddev)
{
	for (sz i = 0; i < values.len; i += 2)
	{
		double r = stddev * math::sqrt(-2.0 * math::ln(uniform()));
		double angle = 2.0 * math::PI * uniform();
		values[i] = mean + r * math::cos(angle);
		if (i + 1 < values.len) values[i + 1] = mean + r * math::sin(angle);
	}
}

fn void main()
{
	normal_values(&data, 50, 4);

	double sum = 0;
	double min_val = data[0];
	double max_val = data[0];
	foreach (x : data)
	{
		sum += x;
		min_val = min(min_val, x);
		max_val = max(max_val, x);
	}
	double mn = sum / SIZE;
	double squares = 0;
	foreach (x : data) squares += (x - mn) * (x - mn);
	double sd = math::sqrt(squares / SIZE);
	io::printfn("Sample mean = %.9f; Stddev = %.9f; max = %.9f; min = %.9f for %d values", mn, sd, max_val, min_val, SIZE);

	// Histogram calculation
	int[BIN_COUNT] bins;
	double bin_width = (max_val - min_val) / BIN_COUNT;
	foreach (value : data)
	{
		int bin_index = min((int)((value - min_val) / bin_width), BIN_COUNT - 1); // the largest value lies on the last edge
		bins[bin_index]++;
	}

	io::printn("Histogram data:");
	foreach (index, count : bins)
	{
		double bin_start = min_val + (double)index * bin_width;
		io::printfn("Bin %d: [%.2f, %.2f] Count: %d", index + 1, bin_start, bin_start + bin_width, count);
	}
}
