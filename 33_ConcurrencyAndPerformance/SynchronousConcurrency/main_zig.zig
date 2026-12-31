// Rosetta Code: Synchronous concurrency - https://rosettacode.org/wiki/Synchronous_concurrency
// Written for this collection from the task description (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");
const Io = std.Io;

// The printer thread prints each line it takes from the queue; when the
// queue is closed and drained it sends back the number of lines printed.
fn printer(io: Io, lines: *Io.Queue([]const u8), counts: *Io.Queue(usize)) void {
    var buf: [4096]u8 = undefined;
    var fw: Io.File.Writer = .init(.stdout(), io, &buf);
    const w = &fw.interface;
    var count: usize = 0;
    while (lines.getOne(io)) |line| {
        w.print("{s}\n", .{line}) catch return;
        count += 1;
    } else |_| {}
    w.flush() catch return;
    counts.putOne(io, count) catch return;
}

pub fn main(init: std.process.Init) !void {
    const io = init.io;
    const gpa = init.gpa;

    var line_buf: [4][]const u8 = undefined;
    var lines: Io.Queue([]const u8) = .init(&line_buf);
    var count_buf: [1]usize = undefined;
    var counts: Io.Queue(usize) = .init(&count_buf);

    const thread = try std.Thread.spawn(.{}, printer, .{ io, &lines, &counts });

    // The reader: send every line of rsc/input.txt to the printer.
    const text = try Io.Dir.cwd().readFileAlloc(io, "rsc/input.txt", gpa, .limited(1 << 20));
    defer gpa.free(text);
    var it = std.mem.splitScalar(u8, text, '\n');
    while (it.next()) |line| {
        if (it.peek() == null and line.len == 0) break;
        try lines.putOne(io, line);
    }
    lines.close(io);

    const n = try counts.getOne(io);
    thread.join();

    var buf: [64]u8 = undefined;
    var fw: Io.File.Writer = .init(.stdout(), io, &buf);
    const w = &fw.interface;
    try w.print("Printed {d} lines.\n", .{n});
    try w.flush();
}
