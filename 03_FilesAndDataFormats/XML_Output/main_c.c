// Rosetta Code: XML/Output - https://rosettacode.org/wiki/XML/Output
// Adapted from the Rosetta Code C solution (GFDL 1.3), updated for the toolchain: libxml2 is not available to zig cc, so the elements are written by hand with entity substitution. See ATTRIBUTION.md.
#include <stdio.h>
#include <stdlib.h>

const char *names[] = {
  "April", "Tam O'Shanter", "Emily", NULL
};
const char *remarks[] = {
  "Bubbly: I'm > Tam and <= Emily",
  "Burns: \"When chapman billies leave the street ...\"",
  "Short & shrift", NULL
};

// Print s with the XML entities substituted; quotes only inside attribute values.
static void put_escaped(const char *s, int in_attribute)
{
  for (; *s; s++) {
    switch (*s) {
      case '&': fputs("&amp;", stdout); break;
      case '<': fputs("&lt;", stdout); break;
      case '>': fputs("&gt;", stdout); break;
      case '"':
        if (in_attribute) fputs("&quot;", stdout); else putchar('"');
        break;
      default: putchar(*s);
    }
  }
}

int main()
{
  const char **next;
  int a;

  puts("<CharacterRemarks>");
  for (next = names, a = 0; *next != NULL; next++, a++) {
    fputs("    <Character name=\"", stdout);
    put_escaped(*next, 1);
    fputs("\">", stdout);
    put_escaped(remarks[a], 0);
    puts("</Character>");
  }
  puts("</CharacterRemarks>");

  return EXIT_SUCCESS;
}
