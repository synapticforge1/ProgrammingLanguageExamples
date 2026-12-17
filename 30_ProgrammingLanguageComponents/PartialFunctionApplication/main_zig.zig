// Rosetta Code: Partial function application - https://rosettacode.org/wiki/Partial_function_application
// Transliterated from main_py.py (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");

const Func = *const fn (i32) i32;

fn fs(f: Func, x: []const i32, out: []i32) void {
    for (x, 0..) |a, i| out[i] = f(a);
}

/// A partially applied fs: f is bound, the sequence is still to come.
const FsPartial = struct {
    f: Func,
    fn call(self: FsPartial, x: []const i32, out: []i32) void {
        fs(self.f, x, out);
    }
};

fn partial(g: Func) FsPartial {
    return .{ .f = g };
}

fn f1(a: i32) i32 {
    return a * 2;
}

fn f2(a: i32) i32 {
    return a * a;
}

fn show(w: *std.Io.Writer, a: []const i32) !void {
    try w.writeAll("[");
    for (a, 0..) |v, i| {
        if (i > 0) try w.writeAll(", ");
        try w.print("{d}", .{v});
    }
    try w.writeAll("]\n");
}

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;

    const fsf1 = partial(f1);
    const fsf2 = partial(f2);
    const s = [_]i32{ 1, 2, 3, 4 };
    var r: [4]i32 = undefined;

    fsf1.call(&s, &r);
    try show(w, &r);
    fsf2.call(&s, &r);
    try show(w, &r);
    try w.flush();
}
