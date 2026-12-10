// Rosetta Code: Text processing/2 - https://rosettacode.org/wiki/Text_processing/2
// Transliterated from main_py.py (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;
    const gpa = init.gpa;

    const text = try std.Io.Dir.cwd().readFileAlloc(init.io, "rsc/readings.txt", gpa, .unlimited);
    defer gpa.free(text);

    var count: u32 = 0;
    var invalid: u32 = 0;
    var all_good: u32 = 0;
    var date_map: std.StringArrayHashMapUnmanaged(u32) = .empty; // insertion ordered
    defer date_map.deinit(gpa);

    var lines = std.mem.splitScalar(u8, text, '\n');
    while (lines.next()) |raw| {
        // a final empty piece after the last newline is not a line
        if (lines.index == null and raw.len == 0) break;
        count += 1;
        var it = std.mem.tokenizeAny(u8, raw, " \t\r");
        var fields: [49][]const u8 = undefined;
        var n: usize = 0;
        while (it.next()) |f| {
            if (n < 49) fields[n] = f;
            n += 1;
        }
        if (n == 49) {
            const e = try date_map.getOrPut(gpa, fields[0]);
            if (e.found_existing) e.value_ptr.* += 1 else e.value_ptr.* = 1;
            var good: u32 = 0;
            var i: usize = 2;
            while (i < 49) : (i += 2) {
                if ((try std.fmt.parseInt(i32, fields[i], 10)) >= 1) good += 1;
            }
            if (good == 24) all_good += 1;
        } else {
            invalid += 1;
        }
    }

    try w.writeAll("File = rsc/readings.txt\n\nDuplicated dates:\n");
    for (date_map.keys(), date_map.values()) |k, v| {
        if (v > 1) try w.print("  {s} ({d} times)\n", .{ k, v });
    }
    const c: f64 = @floatFromInt(count);
    try w.print("\nTotal number of records   : {d}\n", .{count});
    try w.print("Number of invalid records : {d} ({d:.2}%)\n", .{ invalid, @as(f64, @floatFromInt(invalid)) / c * 100.0 });
    try w.print("Number which are all good : {d} ({d:.2}%)\n", .{ all_good, @as(f64, @floatFromInt(all_good)) / c * 100.0 });
    try w.flush();
}
