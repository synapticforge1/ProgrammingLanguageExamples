// Rosetta Code: Window management - https://rosettacode.org/wiki/Window_management
// Transliterated from main_c.c. Task text: GFDL 1.3. See ATTRIBUTION.md.
// Shows rsc/index.html in a window with the webview library (ThirdParty/webview), which uses the system's own browser engine (D100).
// The page calls runSteps, which does everything once, and then closes the window. The buttons of the page work too.
#include <fstream>
#include <iterator>
#include <print>
#include <string>
#include <string_view>
#define WEBVIEW_SHARED // use the built library, not the code in the header
#define WEBVIEW_HEADER
#include "webview.h"
#include "window.h" // hide, move and so on: window.cc, which verify.ts builds into the library

// Does each thing once and prints what the system then reports.
void run_steps(const char *, const char *, void *window)
{
  void *handle = webview_get_window(window);
  window_hide(handle);
  std::println("Window hidden: visible={}", window_visible(handle) != 0);
  window_show(handle);
  std::println("Window shown: visible={}", window_visible(handle) != 0);
  window_minimize(handle);
  std::println("Window minimized: minimized={}", window_minimized(handle) != 0);
  window_restore(handle);
  std::println("Window restored: minimized={} maximized={}", window_minimized(handle) != 0, window_maximized(handle) != 0);
  window_maximize(handle);
  std::println("Window maximized: maximized={}", window_maximized(handle) != 0);
  window_restore(handle);
  std::println("Window restored: minimized={} maximized={}", window_minimized(handle) != 0, window_maximized(handle) != 0);
  window_move(handle, 100, 80);
  std::println("Window moved: x={} y={}", window_x(handle), window_y(handle));
  window_resize(handle, 640, 480);
  std::println("Window resized: width={} height={}", window_width(handle), window_height(handle));
  webview_eval(window, "setTimeout(uiTerminate, 1000)");
}

// The three buttons of the page.
void maximize(const char *, const char *, void *window)
{
  void *handle = webview_get_window(window);
  if (window_maximized(handle)) window_restore(handle);
  else window_maximize(handle);
}

void minimize(const char *, const char *, void *window)
{
  window_minimize(webview_get_window(window));
}

void close_window(const char *, const char *, void *window)
{
  webview_terminate(window);
}

int main()
{
  std::ifstream file{"rsc/index.html"};
  std::string html{std::istreambuf_iterator<char>{file}, {}};
  webview_t window = webview_create(0, nullptr);
  if (!window) { std::println("Window not created"); return 1; }
  webview_set_title(window, "Universal Window Manager");
  webview_set_size(window, 800, 600, WEBVIEW_HINT_NONE);
  webview_bind(window, "runSteps", run_steps, window);
  webview_bind(window, "uiMaximize", maximize, window);
  webview_bind(window, "uiMinimize", minimize, window);
  webview_bind(window, "uiTerminate", close_window, window);
  webview_init(window, "window.addEventListener('DOMContentLoaded', () => setTimeout(runSteps, 500));");
  webview_set_html(window, html.c_str());
  std::println("Window created: Universal Window Manager");
  void *handle = webview_get_window(window);
  webview_run(window); // until terminate ends it
  webview_destroy(window);
  std::println("Window closed: exists={}", window_exists(handle) != 0);
}
