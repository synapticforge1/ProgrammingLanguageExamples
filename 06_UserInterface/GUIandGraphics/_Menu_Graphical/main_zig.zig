// Rosetta Code: Menu - https://rosettacode.org/wiki/Menu
// Transliterated from main_c.c. Task text: GFDL 1.3. See ATTRIBUTION.md.
// Shows rsc/index.html in a window with the webview library (ThirdParty/webview), which uses the system's own browser engine (D100).
// The script below does what a user would: it opens the menu and clicks item 3. The page then calls uiSubmit, which ends the program.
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
fn printLine(_: [*:0]const u8, arguments: [*:0]const u8, _: ?*anyopaque) callconv(.c) void {
    const text = std.mem.span(arguments);
    _ = printf("%.*s\n", @as(c_int, @intCast(text.len - 4)), text.ptr + 2);
}

fn submit(_: [*:0]const u8, arguments: [*:0]const u8, window: ?*anyopaque) callconv(.c) void {
    const text = std.mem.span(arguments);
    _ = printf("You chose : %.*s\n", @as(c_int, @intCast(text.len - 4)), text.ptr + 2);
    _ = webview_terminate(window);
}

pub fn main() u8 {
    const window = webview_create(0, null) orelse {
        _ = printf("Window not created\n");
        return 1;
    };
    _ = webview_set_title(window, "M E N U");
    _ = webview_set_size(window, 500, 450, 0);
    _ = webview_bind(window, "printLine", printLine, window);
    _ = webview_bind(window, "uiSubmit", submit, window);
    _ = webview_init(window, "window.addEventListener('DOMContentLoaded', () => { const items = [...document.querySelectorAll('.dropdown-item')]; printLine('Menu items: ' + items.length); items.forEach(item => printLine(item.textContent)); document.getElementById('main-menu-btn').click(); setTimeout(() => { printLine('Menu item invoked: 3'); items[2].click(); }, 1000); });");
    _ = webview_set_html(window, html);
    _ = printf("Window created: M E N U\n");
    _ = webview_run(window); // until submit ends it
    _ = webview_destroy(window);
    _ = printf("Window closed\n");
    return 0;
}
