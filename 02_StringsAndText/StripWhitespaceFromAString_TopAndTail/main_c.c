// Rosetta Code: Strip whitespace from a string/Top and tail - https://rosettacode.org/wiki/Strip_whitespace_from_a_string/Top_and_tail
// Based on the Rosetta Code C solution (GFDL 1.3) saved earlier in this collection (StripWhitespaceFromAString_TopAndTail_c.c), adapted to the shared test data. See ATTRIBUTION.md.
#define _DEFAULT_SOURCE /* Note (Linux): with -std=c17, strdup is hidden without this */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <ctype.h>

// (as in the original, rtrim removes the leading and ltrim the trailing whitespace)
char *rtrim(const char *s)
{
  while( isspace(*s) || !isprint(*s) ) ++s;
  return strdup(s);
}

char *ltrim(const char *s)
{
  char *r = strdup(s);
  if (r != NULL)
  {
    char *fr = r + strlen(s) - 1;
    while( (isspace(*fr) || !isprint(*fr) || *fr == 0) && fr >= r) --fr;
    *++fr = 0;
  }
  return r;
}

char *trim(const char *s)
{
  char *r = rtrim(s);
  char *f = ltrim(r);
  free(r);
  return f;
}

const char *a = " \t \r \n String with spaces  \t  \r  \n  ";

static void show(const char *s)
{
  putchar('\'');
  for (; *s; ++s)
  {
    if (*s == '\t') fputs("\\t", stdout);
    else if (*s == '\r') fputs("\\r", stdout);
    else if (*s == '\n') fputs("\\n", stdout);
    else putchar(*s);
  }
  puts("'");
}

int main()
{
  char *b = rtrim(a);
  char *c = ltrim(a);
  char *d = trim(a);

  show(a);
  show(b);
  show(c);
  show(d);

  free(b);
  free(c);
  free(d);
  return 0;
}
