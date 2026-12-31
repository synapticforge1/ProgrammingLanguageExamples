// Rosetta Code: Voronoi diagram - https://rosettacode.org/wiki/Voronoi_diagram
// Transliterated from main_py.py (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Shared data (D29, D84): sites and colours from the minstd generator (state starts at 1, state = state * 48271 mod 2147483647, each value = state mod range, drawn as x, y, r, g, b per site); nearest site by squared integer distance, ties to the lowest index; writes the 60x60 image as the plain-text PPM voronoi.ppm.
const std = @import("std");

const W = 60;
const H = 60;
const N = 12;

var state: u64 = 1;

fn nextValue(limit: u64) i32 {
    state = state * 48271 % 2147483647;
    return @intCast(state % limit);
}

pub fn main(init: std.process.Init) !void {
    var nx: [N]i32 = undefined;
    var ny: [N]i32 = undefined;
    var nr: [N]i32 = undefined;
    var ng: [N]i32 = undefined;
    var nb: [N]i32 = undefined;
    for (0..N) |i| {
        nx[i] = nextValue(W);
        ny[i] = nextValue(H);
        nr[i] = nextValue(256);
        ng[i] = nextValue(256);
        nb[i] = nextValue(256);
    }

    const alloc = init.gpa;
    var out: std.ArrayList(u8) = .empty;
    defer out.deinit(alloc);
    try out.print(alloc, "P3\n{d} {d}\n255\n", .{ W, H });
    var y: i32 = 0;
    while (y < H) : (y += 1) {
        var x: i32 = 0;
        while (x < W) : (x += 1) {
            var dmin = (nx[0] - x) * (nx[0] - x) + (ny[0] - y) * (ny[0] - y);
            var j: usize = 0;
            for (1..N) |i| {
                const d = (nx[i] - x) * (nx[i] - x) + (ny[i] - y) * (ny[i] - y);
                if (d < dmin) {
                    dmin = d;
                    j = i;
                }
            }
            if (x > 0) try out.append(alloc, ' ');
            try out.print(alloc, "{d} {d} {d}", .{ nr[j], ng[j], nb[j] });
        }
        try out.append(alloc, '\n');
    }
    const cwd = std.Io.Dir.cwd();
    try cwd.writeFile(init.io, .{ .sub_path = "voronoi.ppm", .data = out.items });

    var obuf: [256]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &obuf);
    const w = &fw.interface;
    try w.print("Wrote voronoi.ppm with {d} sites\n", .{@as(u32, N)});
    try w.flush();
}
