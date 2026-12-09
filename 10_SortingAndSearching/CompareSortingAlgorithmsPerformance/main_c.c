// Rosetta Code: Compare sorting algorithms' performance - https://rosettacode.org/wiki/Compare_sorting_algorithms'_performance
// Adapted from the Rosetta Code C solution (GFDL 1.3): the RC C page only shows the sequence generators and a timing driver (its sorts.h/timeit.h are missing), so the sorts are transliterated from the Rosetta Code Java solution and the driver is reduced to the shared test data. See ATTRIBUTION.md.
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <time.h>

/* ---- sequence generators (RC csequence.c: fillwithconst, fillwithrrange, shuffledrange), int version ---- */
static int fill_constant;

static void setfillconst(int c) { fill_constant = c; }

static void fillwithconst(int *v, int n)
{
  while( --n >= 0 ) v[n] = fill_constant;
}

static void fillwithrange(int *v, int n)
{
  int i;
  for(i = 0; i < n; i++) v[i] = i + 1;
}

/* fixed-seed LCG instead of rand() so every language produces the same sequence */
static void shuffledrange(int *v, int n)
{
  uint32_t state = 12345;
  int i;
  for(i = 0; i < n; i++) {
    state = (state * 1103515245u + 12345u) & 0x7fffffffu;
    v[i] = 1 + (int)((state >> 8) % (uint32_t)(10 * n));
  }
}

/* ---- sorts ---- */
static void bubble_sort(int *a, int size)
{
  int n = size;
  while( n != 0 ) {
    int n2 = 0, i;
    for(i = 1; i < n; i++) {
      if ( a[i-1] > a[i] ) {
        int t = a[i]; a[i] = a[i-1]; a[i-1] = t;
        n2 = i;
      }
    }
    n = n2;
  }
}

static void insertion_sort(int *a, int size)
{
  int index;
  for(index = 1; index < size; index++) {
    int value = a[index], sub = index - 1;
    while( sub >= 0 && a[sub] > value ) {
      a[sub+1] = a[sub];
      sub--;
    }
    a[sub+1] = value;
  }
}

static void quick_rec(int *a, int first, int last)
{
  int pivot, left, right;
  if ( last - first < 1 ) return;
  pivot = a[first + (last - first) / 2];
  left = first; right = last;
  while( left <= right ) {
    while( a[left] < pivot ) left++;
    while( a[right] > pivot ) right--;
    if ( left <= right ) {
      int t = a[left]; a[left] = a[right]; a[right] = t;
      left++; right--;
    }
  }
  if ( first < right ) quick_rec(a, first, right);
  if ( left < last ) quick_rec(a, left, last);
}

static void quick_sort(int *a, int size) { quick_rec(a, 0, size - 1); }

static void radix_sort(int *a, int size)
{
  int *output = malloc(sizeof(int) * size), max = a[0], exponent, i;
  for(i = 1; i < size; i++) if ( a[i] > max ) max = a[i];
  for(exponent = 1; max / exponent > 0; exponent *= 10) {
    int count[10] = {0};
    for(i = 0; i < size; i++) count[(a[i] / exponent) % 10]++;
    for(i = 1; i <= 9; i++) count[i] += count[i-1];
    for(i = size - 1; i >= 0; i--) {
      int t = (a[i] / exponent) % 10;
      output[count[t] - 1] = a[i];
      count[t]--;
    }
    for(i = 0; i < size; i++) a[i] = output[i];
  }
  free(output);
}

static void shell_sort(int *a, int size)
{
  static const int gaps[] = {701, 301, 132, 57, 23, 10, 4, 1}; /* Marcin Ciura's gap sequence */
  int g, i;
  for(g = 0; g < 8; g++) {
    int gap = gaps[g];
    for(i = gap; i < size; i++) {
      int temp = a[i], j = i;
      while( j >= gap && a[j-gap] > temp ) {
        a[j] = a[j-gap];
        j -= gap;
      }
      a[j] = temp;
    }
  }
}

/* ---- driver ---- */
struct testpiece
{
  const char *name;
  void (*action)(int *, int);
};
typedef struct testpiece testpiece_t;
#define MAKEPIECE(N) { #N , N ## _sort }

testpiece_t testpieces[] =
{
  { "Bubble", bubble_sort },
  { "Insert", insertion_sort },
  { "Quick", quick_sort },
  { "Radix", radix_sort },
  { "Shell", shell_sort },
  { NULL, NULL }
};

struct seqdef
{
  const char *name;
  void (*seqcreator)(int *, int);
};
typedef struct seqdef seqdef_t;

seqdef_t seqdefs[] =
{
  { "All Ones", fillwithconst },
  { "Ascending", fillwithrange },
  { "Random", shuffledrange },
  { NULL, NULL }
};

int datlengths[] = {1, 10, 100, 300, 0};

int main()
{
  int i, j, k, z;
  int *tobesorted = malloc(sizeof(int) * 300);
  if ( tobesorted == NULL ) return 1;

  setfillconst(1);

  for(k=0; datlengths[k] > 0; k++) {
    int n = datlengths[k];
    for(j=0; seqdefs[j].name != NULL; j++) {
      for(i=0; testpieces[i].name != NULL; i++) {
        int ok = 1;
        long sum = 0;
        clock_t t0;
        double micros;
        seqdefs[j].seqcreator(tobesorted, n);
        t0 = clock();
        testpieces[i].action(tobesorted, n);
        micros = (double)(clock() - t0) * 1e6 / CLOCKS_PER_SEC;
        for(z=0; z < n; z++) {
          if ( z > 0 && tobesorted[z-1] > tobesorted[z] ) ok = 0;
          sum += tobesorted[z];
        }
        printf("%s %s n=%d sorted=%s sum=%ld\n", seqdefs[j].name, testpieces[i].name, n,
               ok ? "true" : "false", sum);
        fprintf(stderr, "time %s %s n=%d: %.0f us\n", seqdefs[j].name, testpieces[i].name, n, micros);
      }
    }
  }
  free(tobesorted);
  return 0;
}
