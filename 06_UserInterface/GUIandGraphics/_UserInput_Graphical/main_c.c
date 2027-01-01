// Rosetta Code: User input/Graphical - https://rosettacode.org/wiki/User_input/Graphical
// Written for this collection from the task description. Task text: GFDL 1.3. See ATTRIBUTION.md.
// Shows rsc/index.html in a window with the webview library (ThirdParty/webview), which uses the system's own browser engine (D100).
// The script below does what a user would: it fills the two fields and clicks Submit. The page then calls uiSubmit, which ends the program.
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "webview.h"

static char *read_file(const char *path)
{
  FILE *f = fopen(path, "rb");
  if (!f) { printf("Cannot read %s\n", path); exit(1); }
  fseek(f, 0, SEEK_END);
  long size = ftell(f);
  rewind(f);
  char *text = malloc((size_t)size + 1);
  if (!text) { printf("Out of memory\n"); exit(1); }
  size_t n = fread(text, 1, (size_t)size, f);
  text[n] = '\0';
  fclose(f);
  return text;
}

/* The page's arguments arrive as a JSON list, here ["75000","Hello, World"]. Text with quotes or backslashes needs a JSON parser. */
static void submit(const char *id, const char *arguments, void *window)
{
  (void)id;
  int number = atoi(arguments + 2);
  const char *text = strstr(arguments, "\",\"") + 3;
  printf("String entered: %.*s\n", (int)strlen(text) - 2, text);
  printf("Integer entered: %d\n", number);
  webview_terminate(window);
}

int main(void)
{
  char *html = read_file("rsc/index.html");
  webview_t window = webview_create(0, NULL);
  if (!window) { printf("Window not created\n"); return 1; }
  webview_set_title(window, "Input Example");
  webview_set_size(window, 400, 300, WEBVIEW_HINT_NONE);
  webview_bind(window, "uiSubmit", submit, window);
  webview_init(window, "window.addEventListener('DOMContentLoaded', () => { document.getElementById('strInput').value = 'Hello, World'; document.getElementById('numInput').value = '75000'; setTimeout(() => document.getElementById('submitBtn').click(), 1000); });");
  webview_set_html(window, html);
  printf("Window created\n");
  webview_run(window); /* until submit ends it */
  webview_destroy(window);
  printf("Window closed\n");
  free(html);
  return 0;
}
