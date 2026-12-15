// Rosetta Code: System time - https://rosettacode.org/wiki/System_time
// Based on the Rosetta Code C solution (GFDL 1.3), adapted to the shared output (D43). See ATTRIBUTION.md.
// D43: the time goes to stderr; stdout gets one check line computed from the year read (verify ignores stderr).
#include <time.h>
#include <stdio.h>
int main(){
  time_t my_time = time(NULL);
  fprintf(stderr, "%s", ctime(&my_time));
  int year = localtime(&my_time)->tm_year + 1900;
  printf("System time read: year >= 2025: %s\n", year >= 2025 ? "true" : "false");
  return 0;
}
