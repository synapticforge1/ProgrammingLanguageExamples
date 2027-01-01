// Written for this collection: the functions of window.cc, for C, C++ and V. See ATTRIBUTION.md.
// The handle is what webview_get_window gives. The functions that return an int and ask a question give 1 or 0.
#pragma once
#ifdef __cplusplus
extern "C" {
#endif
int window_visible(void *handle);
int window_minimized(void *handle);
int window_maximized(void *handle);
int window_x(void *handle);
int window_y(void *handle);
int window_width(void *handle);
int window_height(void *handle);
int window_exists(void *handle);
void window_hide(void *handle);
void window_show(void *handle);
void window_minimize(void *handle);
void window_maximize(void *handle);
void window_restore(void *handle);
void window_move(void *handle, int x, int y);
void window_resize(void *handle, int width, int height);
#ifdef __cplusplus
}
#endif
