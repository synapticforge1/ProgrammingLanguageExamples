// Rosetta Code: Take notes on the command line - https://rosettacode.org/wiki/Take_notes_on_the_command_line
// Transliterated from main_py.py (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// The note is appended by reading the old text and writing it back with the new lines added.
const std = @import("std");

pub fn main(init: std.process.Init) !void {
    const io = init.io;
    const gpa = init.gpa;
    const args = try init.minimal.args.toSlice(init.arena.allocator());
    const cwd = std.Io.Dir.cwd();
    const old = cwd.readFileAlloc(io, "notes.txt", gpa, .unlimited) catch |e| switch (e) {
        error.FileNotFound => try gpa.alloc(u8, 0),
        else => return e,
    };
    defer gpa.free(old);

    if (args.len == 1) {
        var buf: [4096]u8 = undefined;
        var fw: std.Io.File.Writer = .init(.stdout(), io, &buf);
        const w = &fw.interface;
        try w.writeAll(old);
        try w.flush();
    } else {
        const ns: i96 = std.Io.Clock.real.now(io).nanoseconds;
        const es = std.time.epoch.EpochSeconds{ .secs = @intCast(@divFloor(ns, 1_000_000_000)) };
        const yd = es.getEpochDay().calculateYearDay();
        const md = yd.calculateMonthDay();
        const ds = es.getDaySeconds();
        var out: std.ArrayList(u8) = .empty;
        defer out.deinit(gpa);
        try out.appendSlice(gpa, old);
        try out.print(gpa, "{d:0>4}-{d:0>2}-{d:0>2}T{d:0>2}:{d:0>2}:{d:0>2}\n\t", .{
            yd.year,                 md.month.numeric(),       md.day_index + 1,
            ds.getHoursIntoDay(),    ds.getMinutesIntoHour(),  ds.getSecondsIntoMinute(),
        });
        for (args[1..], 0..) |a, i| {
            if (i > 0) try out.append(gpa, ' ');
            try out.appendSlice(gpa, a);
        }
        try out.append(gpa, '\n');
        try cwd.writeFile(io, .{ .sub_path = "notes.txt", .data = out.items });
    }
}
