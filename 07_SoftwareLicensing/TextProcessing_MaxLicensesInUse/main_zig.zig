// Rosetta Code: Text processing/Max licenses in use - https://rosettacode.org/wiki/Text_processing/Max_licenses_in_use
// Transliterated from main_py.py (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;
    const gpa = init.gpa;

    const text = try std.Io.Dir.cwd().readFileAlloc(init.io, "rsc/mlijobs.txt", gpa, .unlimited);
    defer gpa.free(text);

    var out: i32 = 0;
    var max_out: i32 = -1;
    var max_times: std.ArrayList([]const u8) = .empty;
    defer max_times.deinit(gpa);

    var jobs = std.mem.tokenizeAny(u8, text, "\r\n");
    while (jobs.next()) |job| {
        out += if (std.mem.indexOf(u8, job, "OUT") != null) 1 else -1;
        if (out > max_out) {
            max_out = out;
            max_times.clearRetainingCapacity();
        }
        if (out == max_out) {
            var fields = std.mem.tokenizeAny(u8, job, " \t");
            var i: usize = 0;
            while (i < 3) : (i += 1) _ = fields.next();
            try max_times.append(gpa, fields.next().?);
        }
    }

    try w.print("Maximum simultaneous license use is {d} at the following times:\n", .{max_out});
    for (max_times.items, 0..) |t, i| {
        if (i > 0) try w.writeAll("\n");
        try w.print("  {s}", .{t});
    }
    try w.writeAll("\n");
    try w.flush();
}
