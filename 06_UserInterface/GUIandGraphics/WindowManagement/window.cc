// Written for this collection: what the webview library cannot do with its window (D100). See ATTRIBUTION.md.
// verify.ts builds this file into that library, so every language in this folder calls the same functions. They take the window
// that webview_get_window gives: an NSWindow on a Mac, an HWND on Windows, a GtkWindow on Linux.
// Positions count from the top left of the screen, sizes include the title bar. A change can take a moment (a Mac animates it),
// so each function waits until the system reports the new state, at most three seconds.
#if defined(_WIN32)
#include <windows.h>
#define API extern "C" __declspec(dllexport)
#else
#define API extern "C" __attribute__((visibility("default")))
#endif

#if defined(__APPLE__) // compiled as Objective-C++
#import <Cocoa/Cocoa.h>

static NSWindow *cocoa(void *window) { return (__bridge NSWindow *)window; }
template <typename Done> static void wait_until(Done done) {
  for (int i = 0; i < 150 && !done(); i++) CFRunLoopRunInMode(kCFRunLoopDefaultMode, 0.02, false);
}
static CGFloat screen_height() { return NSScreen.screens.firstObject.frame.size.height; } // a Mac counts from the bottom

API int window_visible(void *w) { return cocoa(w).visible; }
API int window_minimized(void *w) { return cocoa(w).miniaturized; }
API int window_maximized(void *w) { return cocoa(w).zoomed; }
API int window_x(void *w) { return (int)cocoa(w).frame.origin.x; }
API int window_y(void *w) { return (int)(screen_height() - NSMaxY(cocoa(w).frame)); }
API int window_width(void *w) { return (int)cocoa(w).frame.size.width; }
API int window_height(void *w) { return (int)cocoa(w).frame.size.height; }
API int window_exists(void *w) { // compares addresses only, as the window may be gone
  for (NSWindow *other in NSApp.windows)
    if ((__bridge void *)other == w) return 1;
  return 0;
}
API void window_hide(void *w) {
  [cocoa(w) orderOut:nil];
  wait_until([&] { return !window_visible(w); });
}
API void window_show(void *w) {
  [cocoa(w) makeKeyAndOrderFront:nil];
  wait_until([&] { return window_visible(w); });
}
API void window_minimize(void *w) {
  [cocoa(w) miniaturize:nil];
  wait_until([&] { return window_minimized(w); });
}
API void window_maximize(void *w) {
  if (!window_maximized(w)) [cocoa(w) zoom:nil]; // zoom switches between the two sizes
  wait_until([&] { return window_maximized(w); });
}
API void window_restore(void *w) {
  if (window_minimized(w)) [cocoa(w) deminiaturize:nil];
  else if (window_maximized(w)) [cocoa(w) zoom:nil];
  wait_until([&] { return !window_minimized(w) && !window_maximized(w) && window_visible(w); });
}
static void set_frame(void *w, int x, int y, int width, int height) {
  [cocoa(w) setFrame:NSMakeRect(x, screen_height() - y - height, width, height) display:YES];
  wait_until([&] { return window_x(w) == x && window_y(w) == y && window_width(w) == width && window_height(w) == height; });
}

#elif defined(_WIN32)

static HWND hwnd(void *window) { return static_cast<HWND>(window); }
static RECT rect(void *w) {
  RECT r{};
  GetWindowRect(hwnd(w), &r);
  return r;
}
API int window_visible(void *w) { return IsWindowVisible(hwnd(w)) != 0; }
API int window_minimized(void *w) { return IsIconic(hwnd(w)) != 0; }
API int window_maximized(void *w) { return IsZoomed(hwnd(w)) != 0; }
API int window_x(void *w) { return rect(w).left; }
API int window_y(void *w) { return rect(w).top; }
API int window_width(void *w) { return rect(w).right - rect(w).left; }
API int window_height(void *w) { return rect(w).bottom - rect(w).top; }
API int window_exists(void *w) { return IsWindow(hwnd(w)) != 0; }
API void window_hide(void *w) { ShowWindow(hwnd(w), SW_HIDE); } // Windows makes these changes at once
API void window_show(void *w) { ShowWindow(hwnd(w), SW_SHOW); }
API void window_minimize(void *w) { ShowWindow(hwnd(w), SW_MINIMIZE); }
API void window_maximize(void *w) { ShowWindow(hwnd(w), SW_MAXIMIZE); }
API void window_restore(void *w) { ShowWindow(hwnd(w), SW_RESTORE); }
static void set_frame(void *w, int x, int y, int width, int height) { MoveWindow(hwnd(w), x, y, width, height, TRUE); }

#else // Linux, GTK 3. The window manager decides: some ignore these requests, and Wayland never moves a window.
#include <gtk/gtk.h>

static GtkWindow *gtk(void *window) { return GTK_WINDOW(window); }
static int state(void *w) {
  GdkWindow *window = gtk_widget_get_window(GTK_WIDGET(w));
  return window ? gdk_window_get_state(window) : 0;
}
template <typename Done> static void wait_until(Done done) {
  for (int i = 0; i < 150 && !done(); i++) {
    while (gtk_events_pending()) gtk_main_iteration();
    g_usleep(20000);
  }
}
static GdkRectangle rect(void *w) {
  GdkRectangle r{};
  if (GdkWindow *window = gtk_widget_get_window(GTK_WIDGET(w))) gdk_window_get_frame_extents(window, &r);
  return r;
}
API int window_visible(void *w) { return gtk_widget_get_visible(GTK_WIDGET(w)); }
API int window_minimized(void *w) { return (state(w) & GDK_WINDOW_STATE_ICONIFIED) != 0; }
API int window_maximized(void *w) { return gtk_window_is_maximized(gtk(w)); }
API int window_x(void *w) { return rect(w).x; }
API int window_y(void *w) { return rect(w).y; }
API int window_width(void *w) { return rect(w).width; }
API int window_height(void *w) { return rect(w).height; }
API int window_exists(void *w) { // compares addresses only, as the window may be gone
  GList *all = gtk_window_list_toplevels();
  int found = g_list_find(all, w) != nullptr;
  g_list_free(all);
  return found;
}
API void window_hide(void *w) {
  gtk_widget_hide(GTK_WIDGET(w));
  wait_until([&] { return !window_visible(w); });
}
API void window_show(void *w) {
  gtk_window_present(gtk(w));
  wait_until([&] { return window_visible(w); });
}
API void window_minimize(void *w) {
  gtk_window_iconify(gtk(w));
  wait_until([&] { return window_minimized(w); });
}
API void window_maximize(void *w) {
  gtk_window_maximize(gtk(w));
  wait_until([&] { return window_maximized(w); });
}
API void window_restore(void *w) {
  if (window_minimized(w)) gtk_window_deiconify(gtk(w));
  else gtk_window_unmaximize(gtk(w));
  wait_until([&] { return !window_minimized(w) && !window_maximized(w); });
}
static void set_frame(void *w, int x, int y, int width, int height) {
  GdkRectangle outer = rect(w);
  int inner_width, inner_height;
  gtk_window_get_size(gtk(w), &inner_width, &inner_height);
  gtk_window_move(gtk(w), x, y);
  gtk_window_resize(gtk(w), width - (outer.width - inner_width), height - (outer.height - inner_height));
  wait_until([&] { return window_x(w) == x && window_y(w) == y && window_width(w) == width && window_height(w) == height; });
}
#endif

API void window_move(void *w, int x, int y) { set_frame(w, x, y, window_width(w), window_height(w)); }
API void window_resize(void *w, int width, int height) { set_frame(w, window_x(w), window_y(w), width, height); }
