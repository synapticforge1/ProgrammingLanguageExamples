// Rosetta Code: Window management - https://rosettacode.org/wiki/Window_management
// Written for this collection from the task description. Task text: GFDL 1.3. See ATTRIBUTION.md.
// Shows rsc/index.html in a window with the webview library (ThirdParty/webview), which uses the system's own browser engine (D100).
// The page calls runSteps, which does everything once, and then closes the window. The buttons of the page work too.
#include <stdio.h>
#include <stdlib.h>
#include "webview.h"
#include "window.h" /* hide, move and so on: window.cc, which verify.ts builds into the library */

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

static const char *yes(int value) { return value ? "true" : "false"; }

/* Does each thing once and prints what the system then reports. */
static void run_steps(const char *id, const char *arguments, void *window)
{
  (void)id;
  (void)arguments;
  void *handle = webview_get_window(window);
  window_hide(handle);
  printf("Window hidden: visible=%s\n", yes(window_visible(handle)));
  window_show(handle);
  printf("Window shown: visible=%s\n", yes(window_visible(handle)));
  window_minimize(handle);
  printf("Window minimized: minimized=%s\n", yes(window_minimized(handle)));
  window_restore(handle);
  printf("Window restored: minimized=%s maximized=%s\n", yes(window_minimized(handle)), yes(window_maximized(handle)));
  window_maximize(handle);
  printf("Window maximized: maximized=%s\n", yes(window_maximized(handle)));
  window_restore(handle);
  printf("Window restored: minimized=%s maximized=%s\n", yes(window_minimized(handle)), yes(window_maximized(handle)));
  window_move(handle, 100, 80);
  printf("Window moved: x=%d y=%d\n", window_x(handle), window_y(handle));
  window_resize(handle, 640, 480);
  printf("Window resized: width=%d height=%d\n", window_width(handle), window_height(handle));
  webview_eval(window, "setTimeout(uiTerminate, 1000)");
}

/* The three buttons of the page. */
static void maximize(const char *id, const char *arguments, void *window)
{
  (void)id;
  (void)arguments;
  void *handle = webview_get_window(window);
  if (window_maximized(handle)) window_restore(handle);
  else window_maximize(handle);
}

static void minimize(const char *id, const char *arguments, void *window)
{
  (void)id;
  (void)arguments;
  window_minimize(webview_get_window(window));
}

static void terminate(const char *id, const char *arguments, void *window)
{
  (void)id;
  (void)arguments;
  webview_terminate(window);
}

int main(void)
{
  char *html = read_file("rsc/index.html");
  webview_t window = webview_create(0, NULL);
  if (!window) { printf("Window not created\n"); return 1; }
  webview_set_title(window, "Universal Window Manager");
  webview_set_size(window, 800, 600, WEBVIEW_HINT_NONE);
  webview_bind(window, "runSteps", run_steps, window);
  webview_bind(window, "uiMaximize", maximize, window);
  webview_bind(window, "uiMinimize", minimize, window);
  webview_bind(window, "uiTerminate", terminate, window);
  webview_init(window, "window.addEventListener('DOMContentLoaded', () => setTimeout(runSteps, 500));");
  webview_set_html(window, html);
  printf("Window created: Universal Window Manager\n");
  void *handle = webview_get_window(window);
  webview_run(window); /* until terminate ends it */
  webview_destroy(window);
  printf("Window closed: exists=%s\n", yes(window_exists(handle)));
  free(html);
  return 0;
}
