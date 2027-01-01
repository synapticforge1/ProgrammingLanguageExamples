// Rosetta Code: User input/Graphical - https://rosettacode.org/wiki/User_input/Graphical
// Transliterated from main_c.c. Task text: GFDL 1.3. See ATTRIBUTION.md.
// Shows rsc/index.html in a window with the webview library (ThirdParty/webview), which uses the system's own browser engine (D100).
// The script below does what a user would: it fills the two fields and clicks Submit. The page then calls uiSubmit, which ends the program.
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

// The page's arguments arrive as a JSON list, here ["75000","Hello, World"]. Text with quotes or backslashes needs a JSON parser.
fn submit(_: [*:0]const u8, arguments: [*:0]const u8, window: ?*anyopaque) callconv(.c) void {
    const all = std.mem.span(arguments);
    const middle = std.mem.indexOf(u8, all, "\",\"") orelse return;
    const number = std.fmt.parseInt(c_int, all[2..middle], 10) catch 0;
    const text = all[middle + 3 .. all.len - 2];
    _ = printf("String entered: %.*s\n", @as(c_int, @intCast(text.len)), text.ptr);
    _ = printf("Integer entered: %d\n", number);
    _ = webview_terminate(window);
}

pub fn main() u8 {
    const window = webview_create(0, null) orelse {
        _ = printf("Window not created\n");
        return 1;
    };
    _ = webview_set_title(window, "Input Example");
    _ = webview_set_size(window, 400, 300, 0);
    _ = webview_bind(window, "uiSubmit", submit, window);
    _ = webview_init(window, "window.addEventListener('DOMContentLoaded', () => { document.getElementById('strInput').value = 'Hello, World'; document.getElementById('numInput').value = '75000'; setTimeout(() => document.getElementById('submitBtn').click(), 1000); });");
    _ = webview_set_html(window, html);
    _ = printf("Window created\n");
    _ = webview_run(window); // until submit ends it
    _ = webview_destroy(window);
    _ = printf("Window closed\n");
    return 0;
}
