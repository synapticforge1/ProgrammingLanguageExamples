// Original benchmark from this collection (not a Rosetta Code task): Looping
// Transliterated from main_py.py.
const std = @import("std");

pub fn main(init: std.process.Init) !void {
    const gpa = init.gpa;
    const start = std.Io.Timestamp.now(init.io, .awake);

    // Pre-allocated byte buffer; 1,000,000 numbers need 6,888,896 bytes.
    var output = try std.ArrayList(u8).initCapacity(gpa, 8_000_000);
    defer output.deinit(gpa);
    var i: u32 = 1;
    while (i <= 1_000_000) : (i += 1) {
        try output.print(gpa, "{d} ", .{i});
    }

    const elapsed = start.durationTo(std.Io.Timestamp.now(init.io, .awake));
    std.debug.print("{d} milli-s\n", .{@as(f64, @floatFromInt(elapsed.toNanoseconds())) / 1e6});

    // The string itself is not printed (about 6.9 MB); a summary read back from it is.
    const s = output.items;
    const count = std.mem.count(u8, s, " ");
    const body = s[0 .. s.len - 1];
    const last_start = if (std.mem.lastIndexOfScalar(u8, body, ' ')) |p| p + 1 else 0;

    var buf: [1024]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;
    try w.print("Built a string of {d} numbers: {d} characters\n", .{ count, s.len });
    try w.print("Last number: {s}\n", .{body[last_start..]});
    try w.flush();
}
