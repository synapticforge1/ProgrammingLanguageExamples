// Rosetta Code: XML/Input - https://rosettacode.org/wiki/XML/Input
// Adapted from the Rosetta Code C solution (GFDL 1.3), updated for this toolchain: the libxml2 calls are replaced by a small hand-written scanner, because zig run has no libxml2; the shared test data and the walk (print the Name of every Student element) are kept. See ATTRIBUTION.md.
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <ctype.h>

/* Write one code point as UTF-8. */
static void put_utf8(unsigned cp)
{
  if (cp < 0x80) putchar((int)cp);
  else if (cp < 0x800) { putchar(0xC0 | (cp >> 6)); putchar(0x80 | (cp & 0x3F)); }
  else if (cp < 0x10000) { putchar(0xE0 | (cp >> 12)); putchar(0x80 | ((cp >> 6) & 0x3F)); putchar(0x80 | (cp & 0x3F)); }
  else { putchar(0xF0 | (cp >> 18)); putchar(0x80 | ((cp >> 12) & 0x3F)); putchar(0x80 | ((cp >> 6) & 0x3F)); putchar(0x80 | (cp & 0x3F)); }
}

/* Print an attribute value, decoding the XML entities and character references. */
static void print_value(const char *s, size_t n)
{
  size_t i = 0;
  while (i < n) {
    if (s[i] == '&') {
      const char *semi = memchr(s + i, ';', n - i);
      if (semi) {
        size_t len = (size_t)(semi - (s + i + 1));
        char ref[16];
        if (len < sizeof ref) {
          memcpy(ref, s + i + 1, len);
          ref[len] = 0;
          if (ref[0] == '#') {
            unsigned cp = (ref[1] == 'x') ? (unsigned)strtoul(ref + 2, NULL, 16) : (unsigned)strtoul(ref + 1, NULL, 10);
            put_utf8(cp);
          } else if (!strcmp(ref, "amp")) putchar('&');
          else if (!strcmp(ref, "lt")) putchar('<');
          else if (!strcmp(ref, "gt")) putchar('>');
          else if (!strcmp(ref, "quot")) putchar('"');
          else if (!strcmp(ref, "apos")) putchar('\'');
          i = (size_t)(semi - s) + 1;
          continue;
        }
      }
    }
    putchar(s[i++]);
  }
  putchar('\n');
}

static void print_names(const char *p)
{
  while ((p = strchr(p, '<')) != NULL) {
    p++;
    if (*p == '/' || *p == '!' || *p == '?') continue;
    const char *name = p;
    while (isalnum((unsigned char)*p) || *p == '_' || *p == ':' || *p == '-' || *p == '.') p++;
    int is_student = (p - name == 7) && strncmp(name, "Student", 7) == 0;
    while (*p && *p != '>') {
      while (isspace((unsigned char)*p) || *p == '/') p++;
      if (*p == '>' || !*p) break;
      const char *an = p;
      while (*p && *p != '=' && !isspace((unsigned char)*p) && *p != '>') p++;
      size_t alen = (size_t)(p - an);
      while (isspace((unsigned char)*p)) p++;
      if (*p != '=') continue;
      p++;
      while (isspace((unsigned char)*p)) p++;
      char quote = *p++;
      const char *vs = p;
      while (*p && *p != quote) p++;
      const char *ve = p;
      if (*p) p++;
      if (is_student && alen == 4 && strncmp(an, "Name", 4) == 0) print_value(vs, (size_t)(ve - vs));
    }
  }
}

const char *buffer =
  "<Students>\n"
  "    <Student Name=\"April\" Gender=\"F\" DateOfBirth=\"1989-01-02\" />\n"
  "    <Student Name=\"Bob\" Gender=\"M\"  DateOfBirth=\"1990-03-04\" />\n"
  "    <Student Name=\"Chad\" Gender=\"M\"  DateOfBirth=\"1991-05-06\" />\n"
  "    <Student Name=\"Dave\" Gender=\"M\"  DateOfBirth=\"1992-07-08\">\n"
  "        <Pet Type=\"dog\" Name=\"Rover\" />\n"
  "    </Student>\n"
  "    <Student DateOfBirth=\"1993-09-10\" Gender=\"F\" Name=\"&#x00C9;mily\" />\n"
  "</Students>\n";

int main(void)
{
  print_names(buffer);
  return 0;
}
