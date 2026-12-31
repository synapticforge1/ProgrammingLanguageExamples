/* Rosetta Code: Statistics/Basic - https://rosettacode.org/wiki/Statistics/Basic */
/* Based on the Rosetta Code C solution (GFDL 1.3), adapted to the shared test data: avg() is the naive method, the moving record gives the second one. See ATTRIBUTION.md. */
/* Shared data (D29): minstd numbers (state starts at 1, state = state * 48271 mod 2147483647, number = state / 2147483647), one sequence through all five sizes. */
#include <stdio.h>
#include <stdlib.h>
#include <math.h>
#include <stdint.h>

#define n_bins 10

double rand01() {
	static uint64_t state = 1;
	state = state * 48271 % 2147483647;
	return state / 2147483647.0;
}

double avg(int count, double *x, double *stddev, int *hist)
{
	double m = 0, s = 0;

	for (int i = 0; i < n_bins; i++) hist[i] = 0;
	for (int i = 0; i < count; i++) {
		m += (x[i] = rand01());
		hist[(int)(x[i] * n_bins)] ++;
	}

	m /= count;
	for (int i = 0; i < count; i++)
		s += (x[i] - m) * (x[i] - m);
	*stddev = sqrt(s / count);
	return m;
}

void hist_plot(int *hist)
{
	const int max_width = 50;
	int max = 0;
	double inc = 1.0 / n_bins;

	for (int i = 0; i < n_bins; i++)
		if (hist[i] > max) max = hist[i];

	for (int i = 0; i < n_bins; i++) {
		printf("%3.1f: ", i * inc);
		/* scaled so that the longest bar has max_width characters */
		for (int j = 0; j < hist[i] * max_width / max; j++)
			printf("+");
		printf("\n");
	}
}

/*  record for moving average and stddev.  Values kept are sums and sum data^2
 *  to avoid excessive precision loss due to divisions, but some loss is inevitable
 */
typedef struct {
	uint64_t size;
	double sum, x2;
} moving_rec;

void moving_avg(moving_rec *rec, double *data, int count)
{
	double sum = 0, x2 = 0;
	/* not adding data directly to the sum in case both recorded sum and
	 * count of this batch are large; slightly less likely to lose precision*/
	for (int i = 0; i < count; i++) {
		sum += data[i];
		x2 += data[i] * data[i];
	}

	rec->sum += sum;
	rec->x2 += x2;
	rec->size += count;
}

int main()
{
	double m, stddev;
	int hist[n_bins], samples = 10;

	while (samples <= 100000) {
		double *x = malloc(samples * sizeof *x);
		if (!x) return 1;

		printf("\n##\n## %d numbers\n##\n", samples);
		m = avg(samples, x, &stddev, hist);
		printf("  Naive  method: sd: %8.6f, mean: %8.6f\n", stddev, m);

		/* the numbers come in batches; they need not all be kept */
		moving_rec rec = { 0, 0, 0 };
		for (int i = 0; i < samples; i += 100)
			moving_avg(&rec, x + i, samples - i < 100 ? samples - i : 100);
		printf("  Second method: sd: %8.6f, mean: %8.6f\n",
			sqrt(rec.x2 * rec.size - rec.sum * rec.sum) / rec.size,
			rec.sum / rec.size);

		printf("\n");
		hist_plot(hist);
		printf("\n");
		free(x);
		samples *= 10;
	}
}
