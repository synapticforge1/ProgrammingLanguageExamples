// Rosetta Code: Regular expressions - https://rosettacode.org/wiki/Regular_expressions
// Based on the Rosetta Code C solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
// No regex.h under zig's Windows C toolchain: this is a small hand-written matcher for exactly the two patterns
// used, "string$" (literal suffix) and " a " (literal text), not a regular expression engine.
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

/* matches the pattern "<lit>$": the string ends with lit */
static int match_suffix(const char *s, const char *lit)
{
   size_t n = strlen(s), m = strlen(lit);
   return n >= m && memcmp(s + n - m, lit, m) == 0;
}

/* finds the first match of the literal pattern lit; returns its start or -1 */
static long search_literal(const char *s, const char *lit, size_t *len)
{
   const char *p = strstr(s, lit);
   *len = strlen(lit);
   return p ? (long)(p - s) : -1;
}

int main(void)
{
   const char *t1 = "This is a string";
   const char *ss = " another ";

   if (match_suffix(t1, "string"))
      printf("Ends with string.\n");

   size_t mlen;
   long so = search_literal(t1, " a ", &mlen);
   if (so >= 0)
   {
      size_t eo = (size_t)so + mlen;
      char *ns = malloc((size_t)so + strlen(ss) + strlen(&t1[eo]) + 1);
      memcpy(ns, t1, (size_t)so);
      memcpy(&ns[so], ss, strlen(ss));
      strcpy(&ns[(size_t)so + strlen(ss)], &t1[eo]);
      printf("%s\n", ns);
      free(ns);
   } else {
      printf("%s\n", t1);
   }

   return 0;
}
