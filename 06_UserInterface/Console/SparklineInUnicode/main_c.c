// Rosetta Code: Sparkline in unicode - https://rosettacode.org/wiki/Sparkline_in_unicode
// Based on the Rosetta Code C solution (GFDL 1.3), adapted to the shared test data and binning. See ATTRIBUTION.md.
#include <string.h>
#include <stdlib.h>
#include <stdio.h>

static const char *bars[8] = {"▁", "▂", "▃", "▄", "▅", "▆", "▇", "█"};

static void sparkline(const char *line)
{
	double arr[64], min = 0, max = 0;
	char buf[256];
	int i, n = 0;
	strcpy(buf, line);
	for (char *t = strtok(buf, " ,"); t != NULL; t = strtok(NULL, " ,"))
		arr[n++] = atof(t);
	for (i = 0; i < n; i++) {
		if (i == 0) {
			min = arr[i];
			max = arr[i];
		} else {
			min = (min < arr[i] ? min : arr[i]);
			max = (max > arr[i] ? max : arr[i]);
		}
	}
	printf("\nNumbers: %s\n", line);
	printf("  min: %f; max: %f\n  ", min, max);
	for (i = 0; i < n; i++) {
		int k = (int)((arr[i] - min) / (max - min) * 8);
		if (k > 7) k = 7;
		fputs(bars[k], stdout);
	}
	printf("\n");
}

int main(void)
{
	sparkline("0 0 1 1");
	sparkline(" 0 1 19 20");
	sparkline(" 0 999 4000 4999 7000 7999");
	sparkline("1 2 3 4 5 6 7 8 7 6 5 4 3 2 1");
	sparkline("1.5, 0.5 3.5, 2.5 5.5, 4.5 7.5, 6.5 ");
	return 0;
}
