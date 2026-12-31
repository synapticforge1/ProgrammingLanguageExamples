// Rosetta Code: Polynomial long division - https://rosettacode.org/wiki/Polynomial_long_division
// Based on the Rosetta Code C solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// This is the page's second C program (the first needs the GSL library); p_trim is added because D ends in zero coefficients.
#include <stdio.h>
#include <stdlib.h>
#include <stdarg.h>
#include <string.h>

typedef struct {
        int power;
        double * coef;
} poly_t, *poly;

#define E(x, i) (x)->coef[i]

/* passing in negative power to have a zeroed poly */
poly p_new(int power, ...)
{
        int i, zeroed = 0;
        va_list ap;

        if (power < 0) {
                power = -power;
                zeroed = 1;
        }

        poly p = malloc(sizeof(poly_t));
        p->power = power;
        p->coef = malloc(sizeof(double) * ++power);

        if (zeroed)
                for (i = 0; i < power; i++) p->coef[i] = 0;
        else {
                va_start(ap, power);
                for (i = 0; i < power; i++)
                        E(p, i) = va_arg(ap, double);
                va_end(ap);
        }

        return p;
}

void p_del(poly p)
{
        free(p->coef);
        free(p);
}

/* whole numbers print with the given suffix: "" for the input, ".0" for the results */
void p_print(poly p, const char *suffix)
{
        int i;
        printf("[");
        for (i = 0; i <= p->power; i++) {
                double x = E(p, i);
                printf("%s%.14g%s", i ? ", " : "", x, x == (long long)x ? suffix : "");
        }
        printf("]");
}

/* drop the zero coefficients at the top */
void p_trim(poly p)
{
        while (p->power > 0 && ! E(p, p->power)) p->power--;
}

poly p_copy(poly p)
{
        poly q = p_new(-p->power);
        memcpy(q->coef, p->coef, sizeof(double) * (1 + p->power));
        return q;
}

/* p: poly;  d: divisor;  r: remainder; returns quotient */
poly p_div(poly p, poly d, poly* r)
{
        poly q;
        int i, j;

        p_trim(p);
        p_trim(d);
        int power = p->power - d->power;
        double ratio;

        if (power < 0) return 0;

        q = p_new(-power);
        *r= p_copy(p);

        for (i = p->power; i >= d->power; i--) {
                E(q, i - d->power) = ratio = E(*r, i) / E(d, d->power);
                E(*r ,i) = 0;

                for (j = 0; j < d->power; j++)
                        E(*r, i - d->power + j) -= E(d, j) * ratio;
        }
        p_trim(*r);

        return q;
}

int main()
{
        poly p = p_new(3, -42., 0., -12., 1.);
        poly d = p_new(3, -3., 1., 0., 0.);
        poly r;

        printf("POLYNOMIAL LONG DIVISION\n");
        printf("  "); p_print(p, ""); printf(" / "); p_print(d, ""); printf(" =\n");
        poly q = p_div(p, d, &r);
        printf(" "); p_print(q, ".0"); printf(" remainder "); p_print(r, ".0"); printf("\n");

        p_del(p);
        p_del(q);
        p_del(r);
        p_del(d);

        return 0;
}
