// Rosetta Code: Angle difference between two bearings - https://rosettacode.org/wiki/Angle_difference_between_two_bearings
// Transliterated from main_py.py (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");

fn deltaBearing(b1: f64, b2: f64) f64 {
    const r = @rem(b2 - b1, 360.0);
    if (r < -180.0) return r + 360.0;
    if (r >= 180.0) return r - 360.0;
    return r;
}

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;
    const data = [_][2]f64{
        .{ 20, 45 },
        .{ -45, 45 },
        .{ -85, 90 },
        .{ -95, 90 },
        .{ -45, 125 },
        .{ -45, 145 },
        .{ 29.4803, -88.6381 },
        .{ -78.3251, -159.036 },
        .{ -70099.74233810938, 29840.67437876723 },
        .{ -165313.6666297357, 33693.9894517456 },
        .{ 1174.8380510598456, -154146.66490124757 },
        .{ 60175.77306795546, 42213.07192354373 },
    };
    try w.print(".-------- b1 --------.-------- b2 --------.-------- db --------.\n", .{});
    for (data) |d| {
        try w.print("| {d:>19.11}| {d:>19.11}| {d:>19.11}|\n", .{ d[0], d[1], deltaBearing(d[0], d[1]) });
    }
    try w.flush();
}
