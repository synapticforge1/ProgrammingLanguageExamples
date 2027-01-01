// Original example from this collection (not a Rosetta Code task): Beam moment
// Existing Zig version from this collection (written before the 18-language conversion).
// Changed (D93): prints four beams with 6 decimals; it printed the first one in the language's default format.
// The largest bending moment of a simply supported beam of length l under an even load w: w * l * l / 8.
const std = @import("std");

pub fn mom(w: f64, l: f64) f64 {
    return (w * l * l) / 8.0;
}

pub fn main(init: std.process.Init) !void {
    var buf: [1024]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const out = &fw.interface;
    for ([_][2]f64{ .{ 100.0, 10.0 }, .{ 20.0, 6.0 }, .{ 12.5, 4.0 }, .{ 1.5, 0.5 } }) |beam| {
        const w, const l = beam;
        try out.print("w = {d:.6}, l = {d:.6}: moment = {d:.6}\n", .{ w, l, mom(w, l) });
    }
    try out.flush();
}
