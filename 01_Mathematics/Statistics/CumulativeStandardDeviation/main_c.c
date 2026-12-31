/* Rosetta Code: Cumulative standard deviation - https://rosettacode.org/wiki/Cumulative_standard_deviation */
/* Based on the Rosetta Code C solution (GFDL 1.3), adapted to the shared output format. See ATTRIBUTION.md. */
/* A stateful object (struct) that takes one number at a time. */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <math.h>

typedef enum Action { STDDEV, MEAN, VAR, COUNT } Action;

typedef struct stat_obj_struct {
   double sum, sum2;
   size_t num;
   Action action; 
} sStatObject, *StatObject;

StatObject NewStatObject( Action action )
{
  StatObject so;

  so = malloc(sizeof(sStatObject));
  so->sum = 0.0;
  so->sum2 = 0.0;
  so->num = 0;
  so->action = action;
  return so;
}
#define FREE_STAT_OBJECT(so) \
   free(so); so = NULL
double stat_obj_value(StatObject so, Action action)
{
  double num, mean, var, stddev;
    
  if (so->num == 0.0) return 0.0;
  num = so->num;
  if (action==COUNT) return num;
  mean = so->sum/num;
  if (action==MEAN) return mean;
  /* Note (ARM, RISC-V): the C compiler fuses a - b * c into one rounding step there, but not on x64, so the last digits
     differ (the third result is 0.94280904158206291 or 0.94280904158206258); the 14 printed digits do not. */
  var = so->sum2/num - mean*mean;
  if (action==VAR) return var;
  stddev = sqrt(var);
  if (action==STDDEV) return stddev;
  return 0;
}

double stat_object_add(StatObject so, double v)
{
  so->num++;
  so->sum += v;
  so->sum2 += v*v;
  return stat_obj_value(so, so->action);
}

/* 14 significant digits (D74), plus ".0" on a whole number, like Python's repr */
char *fmt(double x, char *buf)
{
  sprintf(buf, "%.14g", x);
  if (!strchr(buf, '.') && !strchr(buf, 'e'))
    strcat(buf, ".0");
  return buf;
}

double v[] = { 2,4,4,4,5,5,7,9 };

int main(void)
{
  size_t i;
  char buf[64];
  StatObject so = NewStatObject( STDDEV );

  for(i=0; i < sizeof(v)/sizeof(double) ; i++)
    printf("%g, %s\n", v[i], fmt(stat_object_add(so, v[i]), buf));

  FREE_STAT_OBJECT(so);
  return 0;
}
