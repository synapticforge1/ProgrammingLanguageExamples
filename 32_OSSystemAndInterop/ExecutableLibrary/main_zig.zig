// Rosetta Code: Executable library - https://rosettacode.org/wiki/Executable_library
// Transliterated from main_go.go (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Single file (D42): this one file holds both parts of the task, the hailstone library functions with their own demo, and the client that uses them.
const std = @import("std");

// ---- the library ----
// Fills seq (recycled, like the Go version) with the hailstone sequence of start.
fn hailstone(a: std.mem.Allocator, start: u64, seq: *std.ArrayList(u64)) !void {
    seq.clearRetainingCapacity();
    var n = start;
    try seq.append(a, n);
    while (n > 1) {
        n = if (n & 1 == 1) 3 * n + 1 else n / 2;
        try seq.append(a, n);
    }
}

fn list(w: *std.Io.Writer, s: []const u64) !void {
    try w.writeAll("[");
    for (s, 0..) |v, i| {
        if (i > 0) try w.writeAll(", ");
        try w.print("{d}", .{v});
    }
    try w.writeAll("]");
}

// The library's own demo.
fn libraryMain(a: std.mem.Allocator, w: *std.Io.Writer) !void {
    var seq: std.ArrayList(u64) = .empty;
    defer seq.deinit(a);
    try hailstone(a, 27, &seq);
    try w.print("hailstone(27) has {d} elements, starts with ", .{seq.items.len});
    try list(w, seq.items[0..4]);
    try w.writeAll(" and ends with ");
    try list(w, seq.items[seq.items.len - 4 ..]);
    try w.writeAll(".\n");

    var max_len: usize = 0;
    var max_n: u64 = 0;
    var i: u64 = 1;
    while (i < 100000) : (i += 1) {
        try hailstone(a, i, &seq);
        if (seq.items.len > max_len) {
            max_len = seq.items.len;
            max_n = i;
        }
    }
    try w.print("Maximum length {d} was found for hailstone({d}) for numbers <100,000\n", .{ max_len, max_n });
}

// ---- the client ----
pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;
    const a = init.gpa;

    try libraryMain(a, w);

    const upto: u64 = 100000;
    var freq: [1000]u32 = @splat(0);
    var seq: std.ArrayList(u64) = .empty;
    defer seq.deinit(a);
    var n: u64 = 1;
    while (n < upto) : (n += 1) {
        try hailstone(a, n, &seq);
        freq[seq.items.len] += 1;
    }
    var best_len: usize = 0;
    var best: u32 = 0;
    for (freq, 0..) |c, k| {
        if (c > best) {
            best = c;
            best_len = k;
        }
    }
    try w.print("The length of hailstone sequence that is most common for\nhailstone(n) where 1<=n<{d}, is {d}. It occurs {d} times.\n", .{ upto, best_len, best });
    try w.flush();
}
