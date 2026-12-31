// Rosetta Code: Web scraping - https://rosettacode.org/wiki/Web_scraping
// Based on the Rosetta Code C solution (GFDL 1.3) saved earlier in this collection (WebScraping_c.c), updated for a live time source and the saved-page fallback. See ATTRIBUTION.md.
// libcurl is not installed for gcc here, so the live fetch shells out to `curl` via popen (fetch, then search, then print).
// regex.h is not available in this MinGW toolchain either, so the regex of the original is replaced by strstr searches.
#define _DEFAULT_SOURCE /* Note (Linux): with -std=c17, pclose and popen are hidden without this */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#define URL "https://www.timeanddate.com/worldclock/timezone/utc"
#define SAVED "rsc/utc_page.html"

// Read everything from a stream into a NUL-terminated heap buffer.
static char *slurp(FILE *f)
{
  size_t cap = 65536, len = 0, n;
  char *buf = malloc(cap + 1);
  while ((n = fread(buf + len, 1, cap - len, f)) > 0) {
    len += n;
    if (len == cap) { cap *= 2; buf = realloc(buf, cap + 1); }
  }
  buf[len] = 0;
  return buf;
}

// Text between the '>' that ends the tag starting at `tag` and the next '<'.
static int element_text(const char *buffer, const char *tag, char *out, size_t outsz)
{
  const char *p = strstr(buffer, tag);
  if (!p) return 0;
  p = strchr(p, '>');
  if (!p) return 0;
  p++;
  const char *e = strchr(p, '<');
  if (!e || (size_t)(e - p) >= outsz) return 0;
  memcpy(out, p, e - p);
  out[e - p] = 0;
  return 1;
}

int main(int argc, char **argv)
{
  int offline = getenv("RC_OFFLINE") && strcmp(getenv("RC_OFFLINE"), "1") == 0;
  for (int i = 1; i < argc; i++) if (strcmp(argv[i], "--offline") == 0) offline = 1;

  char *buffer = NULL;
  if (!offline) {
    FILE *p = popen("curl -sfL -m 15 -A \"Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 Chrome/120 Safari/537.36\" \"" URL "\"", "r");
    if (p) {
      buffer = slurp(p);
      if (pclose(p) != 0 || strlen(buffer) == 0) { free(buffer); buffer = NULL; }
    }
    if (!buffer) fprintf(stderr, "live fetch failed, using saved page %s\n", SAVED);
  }
  if (!buffer) {
    FILE *f = fopen(SAVED, "rb");
    if (!f) { fprintf(stderr, "cannot open %s\n", SAVED); return 1; }
    buffer = slurp(f);
    fclose(f);
  }

  char tm[64], date[128];
  if (!element_text(buffer, "id=ct ", tm, sizeof tm) || !element_text(buffer, "id=ctdat", date, sizeof date)) {
    fprintf(stderr, "time not found in page\n");
    return 1;
  }
  printf("%s %s UTC\n", date, tm);
  free(buffer);
  return 0;
}
