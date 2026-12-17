// Rosetta Code: Anonymous recursion - https://rosettacode.org/wiki/Anonymous_recursion
// Transliterated from main_py.py (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md. Zig has no nested functions; a function-local struct holds the helper.
const std = @import("std");

fn fib(n: i64) ?i64 {
    const Helper = struct {
        fn actualFib(m: i64) i64 {
            if (m < 2) return m;
            return actualFib(m - 1) + actualFib(m - 2);
        }
    };
    if (n < 0) return null;
    return Helper.actualFib(n);
}

pub fn main(init: std.process.Init) !void {
    var buf: [1024]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;
    const ns = [_]i64{ -1, 0, 1, 2, 3, 4, 5, 10 };
    for (ns) |n| {
        if (fib(n)) |r| {
            try w.print("Fib({d}) = {d}\n", .{ n, r });
        } else {
            try w.print("Fib({d}) = None\n", .{n});
        }
    }
    try w.flush();
}
