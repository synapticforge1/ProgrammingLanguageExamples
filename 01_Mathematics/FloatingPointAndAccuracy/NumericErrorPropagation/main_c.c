/* Rosetta Code: Numeric error propagation - https://rosettacode.org/wiki/Numeric_error_propagation */
/* Based on the Rosetta Code C solution (GFDL 1.3), adapted to the shared test data (imprecise_sub added, shared output format). See ATTRIBUTION.md. */
#include <stdlib.h>
#include <string.h>
#include <stdio.h>
#include <math.h>
 
typedef struct{
    double value;
    double delta;
}imprecise;
 
#define SQR(x) ((x) * (x))
imprecise imprecise_add(imprecise a, imprecise b)
{
    imprecise ret;
    ret.value = a.value + b.value;
    ret.delta = sqrt(SQR(a.delta) + SQR(b.delta));
    return ret;
}

imprecise imprecise_sub(imprecise a, imprecise b)
{
    imprecise ret;
    ret.value = a.value - b.value;
    ret.delta = sqrt(SQR(a.delta) + SQR(b.delta));
    return ret;
}
 
imprecise imprecise_mul(imprecise a, imprecise b)
{
    imprecise ret;
    ret.value = a.value * b.value;
    ret.delta = sqrt(SQR(a.value * b.delta) + SQR(b.value * a.delta));
    return ret;
}
 
imprecise imprecise_div(imprecise a, imprecise b)
{
    imprecise ret;
    ret.value = a.value / b.value;
    ret.delta = sqrt(SQR(a.value * b.delta) + SQR(b.value * a.delta)) / SQR(b.value);
    return ret;
}
 
imprecise imprecise_pow(imprecise a, double c)
{
    imprecise ret;
    ret.value = pow(a.value, c);
    ret.delta = fabs(ret.value * c * a.delta / a.value);
    return ret;
}

/* each value rounded to 14 significant digits (D74): %.14g (exact rounding, ties to even), plus ".0" on a whole number (Python's repr) */
void fmt(double x, char *buf)
{
	sprintf(buf, "%.14g", x);
	if (!strchr(buf, '.') && !strchr(buf, 'e'))
		strcat(buf, ".0");
}

char* printImprecise(imprecise val)
{
	char *string = (char*)malloc(80 * sizeof(char));
	char b1[64], b2[64];
	fmt(val.value, b1);
	fmt(val.delta, b2);
	sprintf(string, "I(value=%s, delta=%s)", b1, b2);
	return string;
}
 
int main(void) {
    imprecise x1 = {100, 1.1};
    imprecise y1 = {50, 1.2};
    imprecise x2 = {200, 2.2};
    imprecise y2 = {100, 2.3};
    imprecise d;
 
    d = imprecise_pow(imprecise_add(imprecise_pow(imprecise_sub(x1, x2), 2),imprecise_pow(imprecise_sub(y1, y2), 2)), 0.5);
    printf("Distance between points");
    printf("\n  p1: (%s, %s)",printImprecise(x1),printImprecise(y1));
    printf("\n  and p2: (%s, %s)",printImprecise(x2),printImprecise(y2));
    printf("\n  = %s\n", printImprecise(d));
    return 0;
}
