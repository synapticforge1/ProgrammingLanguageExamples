// Rosetta Code: Numerical integration - https://rosettacode.org/wiki/Numerical_integration
// Based on the Rosetta Code C solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// The three rectangle loops count steps like the solution's trapezium loop: adding h to x again and again drifts and drops the last step on some intervals.
// The "and fractions" lines repeat the float results, as main_py.py does (it has no fraction arithmetic).
#include <stdio.h>

double int_leftrect(double from, double to, double n, double (*func)())
{
   double h = (to-from)/n;
   double sum = 0.0;
   int i;
   for(i = 0;i < n;i++)
      sum += func(from + i * h);
   return h*sum;
}

double int_rightrect(double from, double to, double n, double (*func)())
{
   double h = (to-from)/n;
   double sum = 0.0;
   int i;
   for(i = 0;i < n;i++)
     sum += func(from + i * h+h);
   return h*sum;
}

double int_midrect(double from, double to, double n, double (*func)())
{
   double h = (to-from)/n;
   double sum = 0.0;
   int i;
   for(i = 0;i < n;i++)
     sum += func(from + i * h+h/2.0);
   return h*sum;
}

double int_trapezium(double from, double to, double n, double (*func)())
{
   double h = (to - from) / n;
   double sum = func(from) + func(to);
   int i;
   for(i = 1;i < n;i++)
       sum += 2.0*func(from + i * h);
   return  h * sum / 2.0;
}

double int_simpson(double from, double to, double n, double (*func)())
{
   double h = (to - from) / n;
   double sum1 = 0.0;
   double sum2 = 0.0;
   int i;

   for(i = 0;i < n;i++)
      sum1 += func(from + h * i + h / 2.0);

   for(i = 1;i < n;i++)
      sum2 += func(from + h * i);

   return h / 6.0 * (func(from) + func(to) + 4.0 * sum1 + 2.0 * sum2);
}

/* test */
double f3(double x)
{
  return x;
}

double f2(double x)
{
  return 1.0/x;
}

double f1(double x)
{
  return x*x*x;
}

typedef double (*pfunc)(double, double, double, double (*)());
typedef double (*rfunc)(double);

int main()
{
     int i, j, k;
     double ic;

     pfunc f[5] = {
       int_leftrect, int_midrect,
       int_rightrect, int_trapezium,
       int_simpson
     };
     const char *names[5] = {
       "leftRect", "midRect", "rightRect",
       "trapezium", "simpson"
     };
     rfunc rf[] = { f1, f2, f3, f3 };
     const char *fnames[] = { "cube", "reciprocal", "identity", "identity" };
     double ivals[] = {
       0.0, 1.0,
       1.0, 100.0,
       0.0, 5000.0,
       0.0, 6000.0
     };
     double approx[] = { 100.0, 1000.0, 5000000.0, 6000000.0 };

     const char *notes[] = { "steps", "steps and fractions" };

     for(j=0; j < (int)(sizeof(rf) / sizeof(rfunc)); j++)
       for(k=0; k < 2 ; k++)
         for(i=0; i < 5 ; i++)
         {
           ic = (*f[i])(ivals[2*j], ivals[2*j+1], approx[j], rf[j]);
           printf("%s integrated using %s\n", fnames[j], names[i]);
           printf("  from %.1f to %.1f (%.0f %s) = %.7f\n",
                  ivals[2*j], ivals[2*j+1], approx[j], notes[k], ic);
         }
     return 0;
}
