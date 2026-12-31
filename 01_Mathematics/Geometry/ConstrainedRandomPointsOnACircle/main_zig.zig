// Rosetta Code: Constrained random points on a circle - https://rosettacode.org/wiki/Constrained_random_points_on_a_circle
// Transliterated from main_py.py (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Shared data (D29, D84): points from the minstd generator (state starts at 1, state = state * 48271 mod 2147483647, index = state mod 404); writes the 31x31 grid as the plain-text PPM circle.ppm.
const std = @import("std");

pub fn main(init: std.process.Init) !void {
    var px: [404]i32 = undefined;
    var py: [404]i32 = undefined;
    var n: usize = 0;
    var y: i32 = -15;
    while (y <= 15) : (y += 1) {
        var x: i32 = -15;
        while (x <= 15) : (x += 1) {
            const r2 = x * x + y * y;
            if (r2 >= 100 and r2 <= 225) {
                px[n] = x;
                py[n] = y;
                n += 1;
            }
        }
    }

    var grid = std.mem.zeroes([31][31]u8);
    var state: u64 = 1;
    var i: usize = 0;
    while (i < 100) : (i += 1) {
        state = state * 48271 % 2147483647;
        const k: usize = @intCast(state % n);
        grid[@intCast(py[k] + 15)][@intCast(px[k] + 15)] = 1;
    }

    var buf: [8192]u8 = undefined;
    var len: usize = 0;
    const head = "P3\n31 31\n255\n";
    @memcpy(buf[0..head.len], head);
    len = head.len;
    var count: u32 = 0;
    for (grid) |row| {
        for (row, 0..) |v, x| {
            if (x > 0) {
                buf[len] = ' ';
                len += 1;
            }
            const cell = if (v == 1) "255 0 255" else "0 0 0";
            @memcpy(buf[len .. len + cell.len], cell);
            len += cell.len;
            count += v;
        }
        buf[len] = '\n';
        len += 1;
    }
    const cwd = std.Io.Dir.cwd();
    try cwd.writeFile(init.io, .{ .sub_path = "circle.ppm", .data = buf[0..len] });

    var obuf: [256]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &obuf);
    const w = &fw.interface;
    try w.print("Wrote circle.ppm with {d} distinct points\n", .{count});
    try w.flush();
}
