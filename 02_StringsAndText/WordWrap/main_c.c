/* Rosetta Code: Word wrap - https://rosettacode.org/wiki/Word_wrap */
/* Based on the Rosetta Code C solution (GFDL 1.3), adapted to the shared test data (the line-length test is >= width so a line is at most width wide; the double space after a period is kept, as in Python's textwrap). See ATTRIBUTION.md. */
#include <stdio.h>
#include <string.h>

void wrap_text(char *line_start, int width) {
  char *last_space = 0;
  char *p;

  for (p = line_start; *p; p++) {
    if (*p == '\n') {
      line_start = p + 1;
    }

    if (*p == ' ') {
      last_space = p;
    }

    if (p - line_start >= width && last_space) {
      *last_space = '\n';
      line_start = last_space + 1;
      last_space = 0;
    }
  }
}

char const text[] =
    "Reformat the single paragraph in 'text' to fit in lines of no more than 'width' columns, "
    "and return a new string containing the entire wrapped paragraph.  As with wrap(), tabs are "
    "expanded and other whitespace characters converted to space.  See TextWrapper class for "
    "available keyword args to customize wrapping behaviour.";

int main(void) {
  char buf[sizeof(text)];

  memcpy(buf, text, sizeof(text));
  wrap_text(buf, 75);
  puts(buf);

  puts("");
  memcpy(buf, text, sizeof(text));
  wrap_text(buf, 45);
  puts(buf);

  puts("");
  memcpy(buf, text, sizeof(text));
  wrap_text(buf, 85);
  puts(buf);
  return 0;
}
