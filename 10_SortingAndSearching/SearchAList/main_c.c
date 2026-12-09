// Rosetta Code: Search a list - https://rosettacode.org/wiki/Search_a_list
// Based on the Rosetta Code C solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
#include <stdio.h>
#include <string.h>

const char *haystack[] = {
  "Zig", "Zag", "Wally", "Ronald", "Bush", "Krusty", "Charlie",
  "Bush", "Bozo", NULL
};

int search_needle(const char *needle, const char **hs)
{
  int i = 0;
  while( hs[i] != NULL ) {
    if ( strcmp(hs[i], needle) == 0 ) return i;
    i++;
  }
  return -1;
}

int search_last_needle(const char *needle, const char **hs)
{
  int i, last=0;
  i = last = search_needle(needle, hs);
  if ( last < 0 ) return -1;
  while( hs[++i] != NULL ) {
    if ( strcmp(needle, hs[i]) == 0 ) {
      last = i;
    }
  }
  return last;
}

int main()
{
  const char *needles[] = { "Washington", "Bush" };
  for (int k = 0; k < 2; k++) {
    int idx = search_needle(needles[k], haystack);
    if ( idx == -1 )
      printf("%s is not in haystack\n", needles[k]);
    else
      printf("%d %s\n", idx, needles[k]);
  }
  /* search_last_needle(needle, haystack) gives the last index instead of the first */
  return 0;
}
