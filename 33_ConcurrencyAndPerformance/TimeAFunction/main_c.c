// Rosetta Code: Time a function - https://rosettacode.org/wiki/Time_a_function
// Based on the Rosetta Code C solution (GFDL 1.3) saved earlier in this collection (TimeAFunction_c.c), adapted to the shared test data (the functions of main_py.py; times go to stderr). See ATTRIBUTION.md.
#define _DEFAULT_SOURCE /* Note (Linux): with -std=c17, CLOCK_MONOTONIC and clock_gettime are hidden without this */
#include <stdio.h>
#include <stdlib.h>
#include <math.h>
#include <time.h>

#define REPS 10000

static volatile long sink;

#ifdef CLOCK_PROCESS_CPUTIME_ID
/* cpu time in the current process */
#define CLOCKTYPE  CLOCK_PROCESS_CPUTIME_ID
#else
/* this one should be appropriate to avoid errors on multiprocessors systems */
#define CLOCKTYPE  CLOCK_MONOTONIC
#endif

void nothing(void) {}

int identity(int x) { return x; }

/* qsort of the list l (n values) into out, as in main_py.py */
void qsort_list(const int *l, int n, int *out)
{
  int i, nl = 0, ng = 0;
  if (n <= 1) {
    for (i = 0; i < n; i++) out[i] = l[i];
    return;
  }
  int *lt = malloc(n * sizeof(int)), *ge = malloc(n * sizeof(int));
  for (i = 1; i < n; i++) {
    if (l[i] < l[0]) lt[nl++] = l[i]; else ge[ng++] = l[i];
  }
  qsort_list(lt, nl, out);
  out[nl] = l[0];
  qsort_list(ge, ng, out + nl + 1);
  free(lt);
  free(ge);
}

/* the timed actions, all taking one int so time_it can call any of them */
void act_nothing(int arg) { (void)arg; nothing(); }
void act_identity(int arg) { sink += identity(arg); }
void act_pow(int arg) { sink += (long)pow(2.0, arg); }
void act_qsort(int n)
{
  int in[16], out[16], i;
  for (i = 0; i < n; i++) in[i] = i;
  qsort_list(in, n, out);
  sink += n ? out[n - 1] : 0;
}

/* microseconds per call of action(arg), measured with clock_gettime */
double time_it(void (*action)(int), int arg)
{
  struct timespec tsi, tsf;
  int r;

  clock_gettime(CLOCKTYPE, &tsi);
  for (r = 0; r < REPS; r++) action(arg);
  clock_gettime(CLOCKTYPE, &tsf);

  double elaps_s = difftime(tsf.tv_sec, tsi.tv_sec);
  long elaps_ns = tsf.tv_nsec - tsi.tv_nsec;
  return (elaps_s + ((double)elaps_ns) / 1.0e9) * 1.0e6 / REPS;
}

int main(void)
{
  int n, i;
  printf("nothing() -> none\n");
  fprintf(stderr, "nothing() takes %f microseconds per call\n", time_it(act_nothing, 0));
  printf("identity(1) -> %d\n", identity(1));
  fprintf(stderr, "identity(1) takes %f microseconds per call\n", time_it(act_identity, 1));
  printf("pow(2, 30) -> %.0f\n", pow(2.0, 30));
  fprintf(stderr, "pow(2, 30) takes %f microseconds per call\n", time_it(act_pow, 30));
  for (n = 0; n < 10; n++) {
    int in[16], out[16];
    for (i = 0; i < n; i++) in[i] = i;
    qsort_list(in, n, out);
    printf("qsort(range(%d)) -> [", n);
    for (i = 0; i < n; i++) printf(i ? ", %d" : "%d", out[i]);
    printf("]\n");
    fprintf(stderr, "qsort(range(%d)) takes %f microseconds per call\n", n, time_it(act_qsort, n));
  }
  return 0;
}
