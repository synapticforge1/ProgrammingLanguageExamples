// Rosetta Code: Menu - https://rosettacode.org/wiki/Menu
// Transliterated from main_c.c. Task text: GFDL 1.3. See ATTRIBUTION.md.
// Shows rsc/index.html in a window with the webview library (ThirdParty/webview), which uses the system's own browser engine (D100).
// The script below does what a user would: it opens the menu and clicks item 3. The page then calls uiSubmit, which ends the program.
#include <fstream>
#include <iterator>
#include <print>
#include <string>
#include <string_view>
#define WEBVIEW_SHARED // use the built library, not the code in the header
#define WEBVIEW_HEADER
#include "webview.h"

// The page's arguments arrive as a JSON list, here ["..."].
std::string_view first(const char *arguments)
{
  std::string_view text{arguments};
  return text.substr(2, text.size() - 4);
}

void print_line(const char *, const char *arguments, void *)
{
  std::println("{}", first(arguments));
}

void submit(const char *, const char *arguments, void *window)
{
  std::println("You chose : {}", first(arguments));
  webview_terminate(window);
}

int main()
{
  std::ifstream file{"rsc/index.html"};
  std::string html{std::istreambuf_iterator<char>{file}, {}};
  webview_t window = webview_create(0, nullptr);
  if (!window) { std::println("Window not created"); return 1; }
  webview_set_title(window, "M E N U");
  webview_set_size(window, 500, 450, WEBVIEW_HINT_NONE);
  webview_bind(window, "printLine", print_line, window);
  webview_bind(window, "uiSubmit", submit, window);
  webview_init(window, "window.addEventListener('DOMContentLoaded', () => { const items = [...document.querySelectorAll('.dropdown-item')]; printLine('Menu items: ' + items.length); items.forEach(item => printLine(item.textContent)); document.getElementById('main-menu-btn').click(); setTimeout(() => { printLine('Menu item invoked: 3'); items[2].click(); }, 1000); });");
  webview_set_html(window, html.c_str());
  std::println("Window created: M E N U");
  webview_run(window); // until submit ends it
  webview_destroy(window);
  std::println("Window closed");
}
