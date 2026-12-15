// Rosetta Code: System time - https://rosettacode.org/wiki/System_time
// Transliterated from main_c.c (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// D43: the time goes to stderr; stdout gets one check line computed from the year read (verify ignores stderr).
const std = @import("std");

pub fn main(init: std.process.Init) !void {
    const ns: i96 = std.Io.Clock.real.now(init.io).nanoseconds;
    const secs: u64 = @intCast(@divFloor(ns, 1_000_000_000));
    const es = std.time.epoch.EpochSeconds{ .secs = secs };
    const year = es.getEpochDay().calculateYearDay().year;
    std.debug.print("{d} seconds since the epoch, year {d}\n", .{ secs, year });

    var buf: [256]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;
    try w.print("System time read: year >= 2025: {s}\n", .{if (year >= 2025) "true" else "false"});
    try w.flush();
}
