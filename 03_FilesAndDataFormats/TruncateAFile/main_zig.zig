// Rosetta Code: Truncate a file - https://rosettacode.org/wiki/Truncate_a_file
// Transliterated from main_go.go (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");

const Outcome = enum { done, too_large, not_found };

// Truncates with File.setLength, after the task's two error checks.
fn truncateFile(io: std.Io, name: []const u8, new_size: u64) !Outcome {
    const cwd = std.Io.Dir.cwd();
    const f = cwd.openFile(io, name, .{ .mode = .read_write }) catch return .not_found;
    defer f.close(io);
    if (new_size >= try f.length(io)) return .too_large;
    try f.setLength(io, new_size);
    return .done;
}

fn report(w: *std.Io.Writer, o: Outcome, new_size: u64) !void {
    switch (o) {
        .done => try w.print("Truncated test.txt to {d} bytes\n", .{new_size}),
        .too_large => try w.print("Requested file size isn't less than existing size\n", .{}),
        .not_found => try w.print("File not found\n", .{}),
    }
}

// retries removal (Windows can briefly hold a deleted file)
fn removeWork(io: std.Io) !void {
    const cwd = std.Io.Dir.cwd();
    var i: usize = 0;
    while (i < 50) : (i += 1) {
        cwd.deleteTree(io, "work_zig") catch {};
        cwd.access(io, "work_zig", .{}) catch |e| if (e == error.FileNotFound) return;
        try io.sleep(.fromMilliseconds(20), .awake);
    }
    try cwd.deleteTree(io, "work_zig"); // last try: fails if the folder still cannot go
}

pub fn main(init: std.process.Init) !void {
    const io = init.io;
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), io, &buf);
    const w = &fw.interface;
    const cwd = std.Io.Dir.cwd();
    const path = "work_zig/test.txt";

    try removeWork(io);
    try cwd.createDirPath(io, "work_zig");
    try cwd.copyFile("rsc/test.txt", cwd, path, io, .{});

    var text: [64]u8 = undefined;
    {
        const f = try cwd.openFile(io, path, .{});
        defer f.close(io);
        try w.print("before: test.txt has {d} bytes\n", .{try f.length(io)});
    }
    try report(w, try truncateFile(io, path, 10), 10);
    {
        const f = try cwd.openFile(io, path, .{});
        defer f.close(io);
        const n = try f.readPositionalAll(io, &text, 0);
        try w.print("after: test.txt has {d} bytes: {s}\n", .{ try f.length(io), text[0..n] });
    }
    try report(w, try truncateFile(io, path, 10), 10);
    try report(w, try truncateFile(io, "work_zig/missing.txt", 5), 5);

    try w.flush();
    try removeWork(io);
}
