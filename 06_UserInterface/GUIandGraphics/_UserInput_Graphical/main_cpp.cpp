// Rosetta Code: User input/Graphical - https://rosettacode.org/wiki/User_input/Graphical
// Transliterated from main_c.c. Task text: GFDL 1.3. See ATTRIBUTION.md.
// Shows rsc/index.html in a window with the webview library (ThirdParty/webview), which uses the system's own browser engine (D100).
// The script below does what a user would: it fills the two fields and clicks Submit. The page then calls uiSubmit, which ends the program.
#include <fstream>
#include <iterator>
#include <print>
#include <string>
#include <string_view>
#define WEBVIEW_SHARED // use the built library, not the code in the header
#define WEBVIEW_HEADER
#include "webview.h"

// The page's arguments arrive as a JSON list, here ["75000","Hello, World"]. Text with quotes or backslashes needs a JSON parser.
void submit(const char *, const char *arguments, void *window)
{
  std::string text{arguments};
  const auto middle = text.find("\",\"");
  const int number = std::stoi(text.substr(2, middle - 2));
  std::println("String entered: {}", text.substr(middle + 3, text.size() - middle - 5));
  std::println("Integer entered: {}", number);
  webview_terminate(window);
}

int main()
{
  std::ifstream file{"rsc/index.html"};
  std::string html{std::istreambuf_iterator<char>{file}, {}};
  webview_t window = webview_create(0, nullptr);
  if (!window) { std::println("Window not created"); return 1; }
  webview_set_title(window, "Input Example");
  webview_set_size(window, 400, 300, WEBVIEW_HINT_NONE);
  webview_bind(window, "uiSubmit", submit, window);
  webview_init(window, "window.addEventListener('DOMContentLoaded', () => { document.getElementById('strInput').value = 'Hello, World'; document.getElementById('numInput').value = '75000'; setTimeout(() => document.getElementById('submitBtn').click(), 1000); });");
  webview_set_html(window, html.c_str());
  std::println("Window created");
  webview_run(window); // until submit ends it
  webview_destroy(window);
  std::println("Window closed");
}
