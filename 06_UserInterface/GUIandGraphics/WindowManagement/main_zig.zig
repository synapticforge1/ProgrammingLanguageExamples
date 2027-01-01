// Rosetta Code: Window management - https://rosettacode.org/wiki/Window_management
// Transliterated from main_c.c. Task text: GFDL 1.3. See ATTRIBUTION.md.
// Shows rsc/index.html in a window with the webview library (ThirdParty/webview), which uses the system's own browser engine (D100).
// The page calls runSteps, which does everything once, and then closes the window. The buttons of the page work too.
const std = @import("std");

const Callback = *const fn (id: [*:0]const u8, arguments: [*:0]const u8, window: ?*anyopaque) callconv(.c) void;
extern fn webview_create(debug: c_int, parent: ?*anyopaque) ?*anyopaque;
extern fn webview_destroy(window: *anyopaque) c_int;
extern fn webview_run(window: *anyopaque) c_int;
extern fn webview_terminate(window: ?*anyopaque) c_int;
extern fn webview_set_title(window: *anyopaque, title: [*:0]const u8) c_int;
extern fn webview_set_size(window: *anyopaque, width: c_int, height: c_int, hint: c_int) c_int;
extern fn webview_bind(window: *anyopaque, name: [*:0]const u8, function: Callback, argument: ?*anyopaque) c_int;
extern fn webview_init(window: *anyopaque, script: [*:0]const u8) c_int;
extern fn webview_set_html(window: *anyopaque, html: [*:0]const u8) c_int;
extern fn webview_get_window(window: ?*anyopaque) ?*anyopaque;
extern fn webview_eval(window: ?*anyopaque, script: [*:0]const u8) c_int;
// These functions are in window.cc, which verify.ts builds into the library.
extern fn window_visible(handle: ?*anyopaque) c_int;
extern fn window_minimized(handle: ?*anyopaque) c_int;
extern fn window_maximized(handle: ?*anyopaque) c_int;
extern fn window_x(handle: ?*anyopaque) c_int;
extern fn window_y(handle: ?*anyopaque) c_int;
extern fn window_width(handle: ?*anyopaque) c_int;
extern fn window_height(handle: ?*anyopaque) c_int;
extern fn window_exists(handle: ?*anyopaque) c_int;
extern fn window_hide(handle: ?*anyopaque) void;
extern fn window_show(handle: ?*anyopaque) void;
extern fn window_minimize(handle: ?*anyopaque) void;
extern fn window_maximize(handle: ?*anyopaque) void;
extern fn window_restore(handle: ?*anyopaque) void;
extern fn window_move(handle: ?*anyopaque, x: c_int, y: c_int) void;
extern fn window_resize(handle: ?*anyopaque, width: c_int, height: c_int) void;
extern fn printf(format: [*:0]const u8, ...) c_int;

const html = @embedFile("rsc/index.html");

fn yes(value: c_int) [*:0]const u8 {
    return if (value != 0) "true" else "false";
}

// Does each thing once and prints what the system then reports.
fn runSteps(_: [*:0]const u8, _: [*:0]const u8, window: ?*anyopaque) callconv(.c) void {
    const handle = webview_get_window(window);
    window_hide(handle);
    _ = printf("Window hidden: visible=%s\n", yes(window_visible(handle)));
    window_show(handle);
    _ = printf("Window shown: visible=%s\n", yes(window_visible(handle)));
    window_minimize(handle);
    _ = printf("Window minimized: minimized=%s\n", yes(window_minimized(handle)));
    window_restore(handle);
    _ = printf("Window restored: minimized=%s maximized=%s\n", yes(window_minimized(handle)), yes(window_maximized(handle)));
    window_maximize(handle);
    _ = printf("Window maximized: maximized=%s\n", yes(window_maximized(handle)));
    window_restore(handle);
    _ = printf("Window restored: minimized=%s maximized=%s\n", yes(window_minimized(handle)), yes(window_maximized(handle)));
    window_move(handle, 100, 80);
    _ = printf("Window moved: x=%d y=%d\n", window_x(handle), window_y(handle));
    window_resize(handle, 640, 480);
    _ = printf("Window resized: width=%d height=%d\n", window_width(handle), window_height(handle));
    _ = webview_eval(window, "setTimeout(uiTerminate, 1000)");
}

// The three buttons of the page.
fn maximize(_: [*:0]const u8, _: [*:0]const u8, window: ?*anyopaque) callconv(.c) void {
    const handle = webview_get_window(window);
    if (window_maximized(handle) != 0) window_restore(handle) else window_maximize(handle);
}

fn minimize(_: [*:0]const u8, _: [*:0]const u8, window: ?*anyopaque) callconv(.c) void {
    window_minimize(webview_get_window(window));
}

fn terminate(_: [*:0]const u8, _: [*:0]const u8, window: ?*anyopaque) callconv(.c) void {
    _ = webview_terminate(window);
}

pub fn main() u8 {
    const window = webview_create(0, null) orelse {
        _ = printf("Window not created\n");
        return 1;
    };
    _ = webview_set_title(window, "Universal Window Manager");
    _ = webview_set_size(window, 800, 600, 0);
    _ = webview_bind(window, "runSteps", runSteps, window);
    _ = webview_bind(window, "uiMaximize", maximize, window);
    _ = webview_bind(window, "uiMinimize", minimize, window);
    _ = webview_bind(window, "uiTerminate", terminate, window);
    _ = webview_init(window, "window.addEventListener('DOMContentLoaded', () => setTimeout(runSteps, 500));");
    _ = webview_set_html(window, html);
    _ = printf("Window created: Universal Window Manager\n");
    const handle = webview_get_window(window);
    _ = webview_run(window); // until terminate ends it
    _ = webview_destroy(window);
    _ = printf("Window closed: exists=%s\n", yes(window_exists(handle)));
    return 0;
}
