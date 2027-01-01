// Rosetta Code: Menu - https://rosettacode.org/wiki/Menu
// Written for this collection from the task description. Task text: GFDL 1.3. See ATTRIBUTION.md.
// Shows rsc/index.html in a window with the webview library (ThirdParty/webview), which uses the system's own browser engine (D100).
// The script below does what a user would: it opens the menu and clicks item 3. The page then calls uiSubmit, which ends the program.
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
static void print_line(const char *id, const char *arguments, void *unused)
{
  (void)id;
  (void)unused;
  printf("%.*s\n", (int)strlen(arguments) - 4, arguments + 2);
}

static void submit(const char *id, const char *arguments, void *window)
{
  (void)id;
  printf("You chose : %.*s\n", (int)strlen(arguments) - 4, arguments + 2);
  webview_terminate(window);
}

int main(void)
{
  char *html = read_file("rsc/index.html");
  webview_t window = webview_create(0, NULL);
  if (!window) { printf("Window not created\n"); return 1; }
  webview_set_title(window, "M E N U");
  webview_set_size(window, 500, 450, WEBVIEW_HINT_NONE);
  webview_bind(window, "printLine", print_line, window);
  webview_bind(window, "uiSubmit", submit, window);
  webview_init(window, "window.addEventListener('DOMContentLoaded', () => { const items = [...document.querySelectorAll('.dropdown-item')]; printLine('Menu items: ' + items.length); items.forEach(item => printLine(item.textContent)); document.getElementById('main-menu-btn').click(); setTimeout(() => { printLine('Menu item invoked: 3'); items[2].click(); }, 1000); });");
  webview_set_html(window, html);
  printf("Window created: M E N U\n");
  webview_run(window); /* until submit ends it */
  webview_destroy(window);
  printf("Window closed\n");
  free(html);
  return 0;
}
