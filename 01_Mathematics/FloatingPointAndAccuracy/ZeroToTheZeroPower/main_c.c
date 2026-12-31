// Rosetta Code: Zero to the zero power - https://rosettacode.org/wiki/Zero_to_the_zero_power
// Based on the Rosetta Code C solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// The shared table (as main_py.py): rows and columns are 0, 0.0, Decimal 0, 0, -0.0, Decimal -0.0. A float or int base
// uses pow(); a Decimal base raises on 0 ** 0 (Python's decimal does), printed as <Exception raised>.
// Rosetta Code's complex cpow line is dropped: its result is not the shared output.
#include <stdio.h>
#include <string.h>
#include <math.h>

int main(void)
{
	const char *label[6] = {"0", "0.0", "0", "0", "-0.0", "-0.0"};
	const int decimal[6] = {0, 0, 1, 0, 0, 1};
	const double value[6] = {0.0, 0.0, 0.0, 0.0, -0.0, -0.0};
	for (int i = 0; i < 6; i++) {
		for (int j = 0; j < 6; j++) {
			char ans[32];
			if (!decimal[i]) {
				snprintf(ans, sizeof ans, "%.1f", pow(value[i], value[j]));
			} else if (value[i] == 0.0 && (int)value[j] == 0) {
				strcpy(ans, "<Exception raised>");
			} else {
				strcpy(ans, "0");
			}
			printf("%5s ** %-5s =   %s\n", label[i], label[j], ans);
		}
	}
	return 0;
}
