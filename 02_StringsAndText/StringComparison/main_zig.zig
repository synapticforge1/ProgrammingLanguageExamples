// Rosetta Code: String comparison - https://rosettacode.org/wiki/String_comparison
// Transliterated from main_py.py (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");

// Zig has no < or > on slices: std.mem.order gives the lexical (bytewise) order.
fn report(w: *std.Io.Writer, comptime fmt: []const u8, a: anytype, b: anytype, ord: std.math.Order) !void {
    try w.writeAll("\n");
    if (ord == .lt) try w.print(fmt ++ " is strictly less than " ++ fmt ++ "\n", .{ a, b });
    if (ord != .gt) try w.print(fmt ++ " is less than or equal to " ++ fmt ++ "\n", .{ a, b });
    if (ord == .gt) try w.print(fmt ++ " is strictly greater than " ++ fmt ++ "\n", .{ a, b });
    if (ord != .lt) try w.print(fmt ++ " is greater than or equal to " ++ fmt ++ "\n", .{ a, b });
    if (ord == .eq) try w.print(fmt ++ " is equal to " ++ fmt ++ "\n", .{ a, b });
    if (ord != .eq) try w.print(fmt ++ " is not equal to " ++ fmt ++ "\n", .{ a, b });
}

fn compareStr(w: *std.Io.Writer, a: []const u8, b: []const u8) !void {
    try report(w, "'{s}'", a, b, std.mem.order(u8, a, b));
}

fn compareInt(w: *std.Io.Writer, a: i64, b: i64) !void {
    try report(w, "{d}", a, b, std.math.order(a, b));
}

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;
    try compareStr(w, "YUP", "YUP");
    try compareStr(w, "BALL", "BELL");
    try compareStr(w, "24", "123");
    try compareInt(w, 24, 123);
    try compareInt(w, 5, 5);
    try w.flush();
}
