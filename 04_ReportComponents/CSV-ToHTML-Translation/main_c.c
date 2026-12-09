// Rosetta Code: CSV to HTML translation - https://rosettacode.org/wiki/CSV_to_HTML_translation
// Adapted from the Rosetta Code C solution (GFDL 1.3), updated for the shared test data (header row in THEAD, indented output). See ATTRIBUTION.md.
#include <stdio.h>
#include <string.h>

const char *input =
   "Character,Speech\n"
   "The multitude,The messiah! Show us the messiah!\n"
   "Brians mother,<angry>Now you listen here! He's not the messiah; "
      "he's a very naughty boy! Now go away!</angry>\n"
   "The multitude,Who are you?\n"
   "Brians mother,I'm his mother; that's who!\n"
   "The multitude,Behold his mother! Behold his mother!";

/* print s[0..n) with <, > and & escaped */
static void esc(const char *s, size_t n)
{
   for (size_t i = 0; i < n; i++) {
      switch (s[i]) {
      case '<':  printf("&lt;"); break;
      case '>':  printf("&gt;"); break;
      case '&':  printf("&amp;"); break;
      default:   putchar(s[i]);
      }
   }
}

int main(void)
{
   const char *s = input;
   int rownum = 0;
   printf("<TABLE border=\"1\" summary=\"csv2html extra program output\">\n");
   printf("  <THEAD bgcolor=\"yellow\">\n");
   while (*s) {
      const char *eol = strchr(s, '\n');
      size_t len = eol ? (size_t)(eol - s) : strlen(s);
      const char *cell = s, *end = s + len;
      const char *tag = rownum == 0 ? "TH" : "TD";
      if (rownum == 1) printf("  </THEAD>\n  <TBODY bgcolor=\"orange\">\n");
      printf("    <TR>\n");
      for (;;) {
         const char *comma = memchr(cell, ',', (size_t)(end - cell));
         const char *stop = comma ? comma : end;
         printf("      <%s>", tag);
         esc(cell, (size_t)(stop - cell));
         printf("</%s>\n", tag);
         if (!comma) break;
         cell = comma + 1;
      }
      printf("    </TR>\n");
      rownum++;
      s += len;
      if (*s == '\n') s++;
   }
   printf("  </TBODY>\n</TABLE>\n");
   return 0;
}
