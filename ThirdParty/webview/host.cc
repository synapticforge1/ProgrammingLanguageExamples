// Written for this collection: a window of the webview library in a program of its own (D101), for languages that cannot run on the
// first thread of their program. A Mac opens windows only there, and Dart never runs there.
// The other program starts this one and talks to it through stdin and stdout.
//   It sends:  title <n>, html <n>, init <n>, eval <n>, bind <n>   then a line end and a text of n bytes
//              size <width> <height>, terminate
//              window <action> [<a> <b>]                           in a folder with a window.cc: hide, show, move ...
//   It gets:   ready                                               the window exists
//              call <name> <arguments>                             the page called a bound function; the arguments are a JSON list
//              value <number>                                      the answer to every "window" line, 0 for an action
//              closed <number>                                     the end: 1 if the window still exists, otherwise 0
// When stdin ends, the window closes.
#include "webview.h"
#include <cstdio>
#include <iostream>
#include <map>
#include <memory>
#include <sstream>
#include <string>
#include <thread>
#if defined(_WIN32)
#include <fcntl.h>
#include <io.h>
#endif
#if defined(HOST_WINDOW_ACTIONS) // verify.ts sets it in a folder with a window.cc
#include "window.h"
#endif

struct Command { std::string name, text, action; int a = 0, b = 0; };
static webview_t view;
static std::map<std::string, std::string> bound; // gives each bound name an address that stays

static void send(const std::string &line) {
  std::fputs((line + "\n").c_str(), stdout);
  std::fflush(stdout);
}

static void page_calls(const char *, const char *arguments, void *name) {
  send("call " + *static_cast<std::string *>(name) + " " + arguments);
}

static int window_action(const Command &c) {
#if defined(HOST_WINDOW_ACTIONS)
  void *w = webview_get_window(view);
  if (c.action == "visible") return window_visible(w);
  if (c.action == "minimized") return window_minimized(w);
  if (c.action == "maximized") return window_maximized(w);
  if (c.action == "x") return window_x(w);
  if (c.action == "y") return window_y(w);
  if (c.action == "width") return window_width(w);
  if (c.action == "height") return window_height(w);
  if (c.action == "hide") window_hide(w);
  if (c.action == "show") window_show(w);
  if (c.action == "minimize") window_minimize(w);
  if (c.action == "maximize") window_maximize(w);
  if (c.action == "restore") window_restore(w);
  if (c.action == "move") window_move(w, c.a, c.b);
  if (c.action == "resize") window_resize(w, c.a, c.b);
#else
  (void)c;
#endif
  return 0;
}

// Runs on the first thread, one command after the other.
static void perform(webview_t, void *argument) {
  std::unique_ptr<Command> c(static_cast<Command *>(argument));
  if (c->name == "title") webview_set_title(view, c->text.c_str());
  else if (c->name == "html") webview_set_html(view, c->text.c_str());
  else if (c->name == "init") webview_init(view, c->text.c_str());
  else if (c->name == "eval") webview_eval(view, c->text.c_str());
  else if (c->name == "bind") webview_bind(view, c->text.c_str(), page_calls, &(bound[c->text] = c->text));
  else if (c->name == "size") webview_set_size(view, c->a, c->b, WEBVIEW_HINT_NONE);
  else if (c->name == "window") send("value " + std::to_string(window_action(*c)));
  else if (c->name == "terminate") webview_terminate(view);
}

static void read_commands() {
  std::string line;
  while (std::getline(std::cin, line)) {
    std::unique_ptr<Command> c(new Command);
    std::istringstream words(line);
    words >> c->name;
    if (c->name == "size") words >> c->a >> c->b;
    else if (c->name == "window") words >> c->action >> c->a >> c->b;
    else if (c->name != "terminate") {
      size_t size = 0;
      words >> size;
      c->text.resize(size);
      if (size > 0) std::cin.read(&c->text[0], static_cast<std::streamsize>(size));
    }
    bool last = c->name == "terminate";
    webview_dispatch(view, perform, c.release());
    if (last) return;
  }
  Command *end = new Command;
  end->name = "terminate";
  webview_dispatch(view, perform, end);
}

int main() {
#if defined(_WIN32)
  _setmode(_fileno(stdin), _O_BINARY);
  _setmode(_fileno(stdout), _O_BINARY);
#endif
  view = webview_create(0, nullptr);
  if (!view) return 1;
  send("ready");
  std::thread(read_commands).detach();
  webview_run(view);
  void *window = webview_get_window(view);
  webview_destroy(view);
#if defined(HOST_WINDOW_ACTIONS)
  send("closed " + std::to_string(window_exists(window)));
#else
  (void)window;
  send("closed 0");
#endif
  std::fflush(stdout);
  std::_Exit(0); // the reading thread may still wait for a line
}
