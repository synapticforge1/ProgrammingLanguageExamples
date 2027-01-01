// Rosetta Code: Window creation - https://rosettacode.org/wiki/Window_creation
// Transliterated from main_c.c. Task text: GFDL 1.3. See ATTRIBUTION.md.
// Shows rsc/index.html in a window with the webview library (ThirdParty/webview), which uses the system's own browser engine (D100).
// After a second the page calls closeWindow with its heading: the program prints it and closes the window.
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
extern fn printf(format: [*:0]const u8, ...) c_int;

const html = @embedFile("rsc/index.html");

// The page's arguments arrive as a JSON list, here ["..."].
fn closeWindow(_: [*:0]const u8, arguments: [*:0]const u8, window: ?*anyopaque) callconv(.c) void {
    const text = std.mem.span(arguments);
    _ = printf("The page shows: %.*s\n", @as(c_int, @intCast(text.len - 4)), text.ptr + 2);
    _ = webview_terminate(window);
}

pub fn main() u8 {
    const window = webview_create(0, null) orelse {
        _ = printf("Window not created\n");
        return 1;
    };
    _ = webview_set_title(window, "Hello");
    _ = webview_set_size(window, 800, 600, 0);
    _ = webview_bind(window, "closeWindow", closeWindow, window);
    _ = webview_init(window, "window.addEventListener('DOMContentLoaded', () => setTimeout(() => closeWindow(document.querySelector('h1').textContent), 1000));");
    _ = webview_set_html(window, html);
    _ = printf("Window created: Hello\n");
    _ = webview_run(window); // until closeWindow ends it
    _ = webview_destroy(window);
    _ = printf("Window closed\n");
    return 0;
}
