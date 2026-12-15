// Rosetta Code: Call a function in a shared library - https://rosettacode.org/wiki/Call_a_function_in_a_shared_library
// Transliterated from main_c.c (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// std.DynLib has no Windows backend in Zig 0.17, so Windows calls LoadLibraryA/GetProcAddress directly.
const std = @import("std");
const builtin = @import("builtin");

var handle: i32 = 0;

fn myOpenImage(path: [*:0]const u8) i32 {
    std.debug.print("internal openimage opens {s}...\n", .{path});
    defer handle += 1;
    return handle;
}

const OpenImage = *const fn ([*:0]const u8) callconv(.c) c_int;

const win = struct {
    extern "kernel32" fn LoadLibraryA(name: [*:0]const u8) callconv(.winapi) ?*anyopaque;
    extern "kernel32" fn GetProcAddress(module: *anyopaque, name: [*:0]const u8) callconv(.winapi) ?*anyopaque;
    extern "kernel32" fn FreeLibrary(module: *anyopaque) callconv(.winapi) c_int;
};

// Loads the library and looks up openimage; null when either is missing.
fn lookupOpenImage(path: [:0]const u8) ?OpenImage {
    if (builtin.os.tag == .windows) {
        const lib = win.LoadLibraryA(path.ptr) orelse return null;
        const sym = win.GetProcAddress(lib, "openimage") orelse return null;
        return @ptrCast(sym);
    } else {
        var lib = std.DynLib.open(path) catch return null;
        return lib.lookup(OpenImage, "openimage");
    }
}

pub fn main(init: std.process.Init) !void {
    const dir = init.environ_map.get("EXAMPLE_BUILD_DIR") orelse ".";
    const name = if (builtin.os.tag == .windows) "fakeimglib.dll" else "libfakeimglib.so";
    var path_buf: [1024]u8 = undefined;
    const path = try std.fmt.bufPrintSentinel(&path_buf, "{s}/{s}", .{ dir, name }, 0);

    const imghandle: i32 = if (lookupOpenImage(path)) |openimage|
        openimage("path/to/image")
    else
        myOpenImage("path/to/image");

    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;
    try w.print("opened with handle {d}\n", .{imghandle});
    try w.flush();
}
