// Rosetta Code: Window creation - https://rosettacode.org/wiki/Window_creation
// Transliterated from main_c.c. Task text: GFDL 1.3. See ATTRIBUTION.md.
// Shows rsc/index.html in a window with the webview library (ThirdParty/webview), which uses the system's own browser engine (D100).
// After a second the page calls closeWindow with its heading: the program prints it and closes the window.
#include <fstream>
#include <iterator>
#include <print>
#include <string>
#include <string_view>
#define WEBVIEW_SHARED // use the built library, not the code in the header
#define WEBVIEW_HEADER
#include "webview.h"

// The page's arguments arrive as a JSON list, here ["..."].
void close_window(const char *, const char *arguments, void *window)
{
  std::string_view text{arguments};
  std::println("The page shows: {}", text.substr(2, text.size() - 4));
  webview_terminate(window);
}

int main()
{
  std::ifstream file{"rsc/index.html"};
  std::string html{std::istreambuf_iterator<char>{file}, {}};
  webview_t window = webview_create(0, nullptr);
  if (!window) { std::println("Window not created"); return 1; }
  webview_set_title(window, "Hello");
  webview_set_size(window, 800, 600, WEBVIEW_HINT_NONE);
  webview_bind(window, "closeWindow", close_window, window);
  webview_init(window, "window.addEventListener('DOMContentLoaded', () => setTimeout(() => closeWindow(document.querySelector('h1').textContent), 1000));");
  webview_set_html(window, html.c_str());
  std::println("Window created: Hello");
  webview_run(window); // until close_window ends it
  webview_destroy(window);
  std::println("Window closed");
}
