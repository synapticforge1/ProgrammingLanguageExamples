// Rosetta Code: String matching - https://rosettacode.org/wiki/String_matching
// Based on the Rosetta Code C solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
#include <string.h>
#include <stdio.h>

int startsWith(const char* container, const char* target)
{
  size_t clen = strlen(container), tlen = strlen(target);
  if (clen < tlen)
    return 0;
  return strncmp(container, target, tlen) == 0;
}

int endsWith(const char* container, const char* target)
{
  size_t clen = strlen(container), tlen = strlen(target);
  if (clen < tlen)
    return 0;
  return strncmp(container + clen - tlen, target, tlen) == 0;
}

int doesContain(const char* container, const char* target)
{
  return strstr(container, target) != 0;
}

static const char* tf(int b)
{
  return b ? "True" : "False";
}

int main(void)
{
  const char* s1 = "abracadabra";
  const char* s2 = "abra";

  printf("%s begins with %s: %s\n", s1, s2, tf(startsWith(s1, s2)));
  printf("%s ends with %s: %s\n", s1, s2, tf(endsWith(s1, s2)));
  if (doesContain(s1, s2)) {
    printf("%s contains %s at these indices: ", s1, s2);
    const char* p = s1;
    int first = 1;
    while ((p = strstr(p, s2)) != NULL) {
      printf("%s%d", first ? "" : ", ", (int)(p - s1));
      first = 0;
      p++;
    }
    printf("\n");
  } else {
    printf("%s does not contain %s.\n", s1, s2);
  }
  return 0;
}
