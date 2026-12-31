// Original benchmark from this collection (not a Rosetta Code task): Nsieve
// Transliterated from main_py.py (not a Rosetta Code task). See ATTRIBUTION.md.
const std = @import("std");

fn nsieve(w: *std.Io.Writer, gpa: std.mem.Allocator, n: usize) !void {
    var count: usize = 0;
    const flags = try gpa.alloc(bool, n);
    defer gpa.free(flags);
    @memset(flags, false);
    var i: usize = 2;
    while (i < n) : (i += 1) {
        if (!flags[i]) {
            count += 1;
            var j = i << 1;
            while (j < n) : (j += i) flags[j] = true;
        }
    }
    try w.print("Primes up to {d:>8} {d:>8}\n", .{ n, count });
}

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;
    var n: u6 = 4;
    const args = try init.minimal.args.toSlice(init.arena.allocator());
    if (args.len > 1) n = try std.fmt.parseInt(u6, args[1], 10);
    var i: u6 = 0;
    while (i < 3) : (i += 1) try nsieve(w, init.gpa, @as(usize, 10000) << (n - i));
    try w.flush();
}
