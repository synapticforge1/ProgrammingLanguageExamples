// Rosetta Code: System time - https://rosettacode.org/wiki/System_time
// Transliterated from main_c.c (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// D43: the time goes to stderr; stdout gets one check line computed from the year read (verify ignores stderr).
// Changed (D102): every language prints the time as YYYY-MM-DD HH:MM:SS UTC.
const std = @import("std");

pub fn main(init: std.process.Init) !void {
    const ns: i96 = std.Io.Clock.real.now(init.io).nanoseconds;
    const secs: u64 = @intCast(@divFloor(ns, 1_000_000_000));
    const es = std.time.epoch.EpochSeconds{ .secs = secs };
    const year_day = es.getEpochDay().calculateYearDay();
    const year = year_day.year;
    const month_day = year_day.calculateMonthDay();
    const day = es.getDaySeconds();
    std.debug.print("{d}-{d:0>2}-{d:0>2} {d:0>2}:{d:0>2}:{d:0>2} UTC\n", .{
        year,                   month_day.month.numeric(), month_day.day_index + 1,
        day.getHoursIntoDay(), day.getMinutesIntoHour(),  day.getSecondsIntoMinute(),
    });

    var buf: [256]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;
    try w.print("System time read: year >= 2025: {s}\n", .{if (year >= 2025) "true" else "false"});
    try w.flush();
}
