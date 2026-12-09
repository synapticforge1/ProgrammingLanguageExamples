// Rosetta Code: Sorting algorithms/Bogosort - https://rosettacode.org/wiki/Sorting_algorithms/Bogosort
// Transliterated from main_c.c (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");

// Deterministic LCG shared by every language version of this example.
var state: u64 = 12345;

fn rnd() usize {
    state = (state * 1664525 + 1013904223) % 4294967296;
    return @intCast(state >> 16);
}

fn isSorted(a: []const i32) bool {
    var i: usize = 1;
    while (i < a.len) : (i += 1) {
        if (a[i] < a[i - 1]) return false;
    }
    return true;
}

fn shuffle(a: []i32) void {
    var i: usize = a.len - 1;
    while (i >= 1) : (i -= 1) {
        const j = rnd() % (i + 1);
        const t = a[i];
        a[i] = a[j];
        a[j] = t;
    }
}

fn bogosort(a: []i32) u32 {
    var count: u32 = 0;
    while (!isSorted(a)) {
        shuffle(a);
        count += 1;
    }
    return count;
}

fn show(w: *std.Io.Writer, a: []const i32) !void {
    for (a, 0..) |v, i| {
        if (i > 0) try w.writeAll(" ");
        try w.print("{d}", .{v});
    }
    try w.writeAll("\n");
}

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;
    var a = [_]i32{ 4, 2, 5, 1, 3, 2 };
    try show(w, &a);
    _ = bogosort(&a);
    try show(w, &a);
    try w.flush();
}
