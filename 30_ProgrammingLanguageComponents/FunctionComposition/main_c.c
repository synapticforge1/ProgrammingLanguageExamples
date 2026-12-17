/* Rosetta Code: Function composition - https://rosettacode.org/wiki/Function_composition */
/* Based on the Rosetta Code C solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md. */
#include <stdlib.h>

/* generic interface for functors from double to double */
typedef struct double_to_double {
  double (*fn)(struct double_to_double *, double);
} double_to_double;

#define CALL(f, x) f->fn(f, x)


/* functor returned by compose */
typedef struct compose_functor {
  double (*fn)(struct compose_functor *, double);
  double_to_double *f;
  double_to_double *g;
} compose_functor;
/* function to be used in "fn" in preceding functor */
double compose_call(compose_functor *this, double x) {
  return CALL(this->f, CALL(this->g, x));
}
/* returns functor that is the composition of functors
   f & g. caller is responsible for deallocating memory */
double_to_double *compose(double_to_double *f,
                          double_to_double *g) {
  compose_functor *result = malloc(sizeof(compose_functor));
  result->fn = &compose_call;
  result->f = f;
  result->g = g;
  return (double_to_double *)result;
}



#include <math.h>

/* we can make functors for sin and asin by using 
   the following as "fn" in a functor */
double sin_call(double_to_double *this, double x) {
  return sin(x);
}
double asin_call(double_to_double *this, double x) {
  return asin(x);
}
/* the same for the other two pairs of the shared test */
double cos_call(double_to_double *this, double x) {
  return cos(x);
}
double acos_call(double_to_double *this, double x) {
  return acos(x);
}
double cube_call(double_to_double *this, double x) {
  return pow(x, 3.0);
}
double cuberoot_call(double_to_double *this, double x) {
  return pow(x, 1.0 / 3.0);
}

double_to_double *make(double (*fn)(double_to_double *, double)) {
  double_to_double *f = malloc(sizeof(double_to_double));
  f->fn = fn;
  return f;
}



#include <stdio.h>
#include <string.h>

/* each value rounded to 14 significant digits (D74): %.14g also drops the trailing zeros */
void shortest(double x, char *buf) {
  snprintf(buf, 32, "%.14g", x);
}

int main() {
  double_to_double *my_sin = make(&sin_call);
  double_to_double *my_asin = make(&asin_call);
  double_to_double *my_cos = make(&cos_call);
  double_to_double *my_acos = make(&acos_call);
  double_to_double *my_cube = make(&cube_call);
  double_to_double *my_cuberoot = make(&cuberoot_call);

  double_to_double *fs[3];
  fs[0] = compose(my_sin, my_asin);
  fs[1] = compose(my_cos, my_acos);
  fs[2] = compose(my_cube, my_cuberoot);

  printf("[");
  for (int i = 0; i < 3; i++) {
    char buf[32];
    shortest(CALL(fs[i], 0.5), buf);
    printf("%s%s", i ? ", " : "", buf);
  }
  printf("]\n");

  for (int i = 0; i < 3; i++) free(fs[i]);
  free(my_sin);
  free(my_asin);
  free(my_cos);
  free(my_acos);
  free(my_cube);
  free(my_cuberoot);

  return 0;
}
