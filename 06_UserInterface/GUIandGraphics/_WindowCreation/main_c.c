// Rosetta Code: Window creation - https://rosettacode.org/wiki/Window_creation
// Written for this collection from the task description. Task text: GFDL 1.3. See ATTRIBUTION.md.
// Shows rsc/index.html in a window with the webview library (ThirdParty/webview), which uses the system's own browser engine (D100).
// After a second the page calls closeWindow with its heading: the program prints it and closes the window.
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

/* The page's arguments arrive as a JSON list, here ["..."]. */
static void close_window(const char *id, const char *arguments, void *window)
{
  (void)id;
  printf("The page shows: %.*s\n", (int)strlen(arguments) - 4, arguments + 2);
  webview_terminate(window);
}

int main(void)
{
  char *html = read_file("rsc/index.html");
  webview_t window = webview_create(0, NULL);
  if (!window) { printf("Window not created\n"); return 1; }
  webview_set_title(window, "Hello");
  webview_set_size(window, 800, 600, WEBVIEW_HINT_NONE);
  webview_bind(window, "closeWindow", close_window, window);
  webview_init(window, "window.addEventListener('DOMContentLoaded', () => setTimeout(() => closeWindow(document.querySelector('h1').textContent), 1000));");
  webview_set_html(window, html);
  printf("Window created: Hello\n");
  webview_run(window); /* until close_window ends it */
  webview_destroy(window);
  printf("Window closed\n");
  free(html);
  return 0;
}
