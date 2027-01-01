// Rosetta Code: System time - https://rosettacode.org/wiki/System_time
// Based on the Rosetta Code C solution (GFDL 1.3), adapted to the shared output (D43). See ATTRIBUTION.md.
// D43: the time goes to stderr; stdout gets one check line computed from the year read (verify ignores stderr).
// Changed (D102): every language prints the time as YYYY-MM-DD HH:MM:SS UTC.
#include <time.h>
#include <stdio.h>
int main(){
  time_t my_time = time(NULL);
  struct tm *utc = gmtime(&my_time);
  char text[32];
  strftime(text, sizeof text, "%Y-%m-%d %H:%M:%S UTC", utc);
  fprintf(stderr, "%s\n", text);
  int year = utc->tm_year + 1900;
  printf("System time read: year >= 2025: %s\n", year >= 2025 ? "true" : "false");
  return 0;
}
