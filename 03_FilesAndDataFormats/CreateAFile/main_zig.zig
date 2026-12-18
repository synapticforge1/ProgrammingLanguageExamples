// Rosetta Code: Create a file - https://rosettacode.org/wiki/Create_a_file
// Transliterated from main_c.c (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Works in work_zig/ and skips the filesystem root (D82); removal retries (Windows can briefly hold a deleted file).
const std = @import("std");

// Windows can briefly hold a deleted file, so removal retries.
fn removeWork(io: std.Io, cwd: std.Io.Dir) void {
    var i: usize = 0;
    while (i < 50) : (i += 1) {
        cwd.deleteTree(io, "work_zig") catch {};
        cwd.access(io, "work_zig", .{}) catch return;
        io.sleep(.fromMilliseconds(20), .awake) catch {};
    }
}

pub fn main(init: std.process.Init) !void {
    const io = init.io;
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), io, &buf);
    const w = &fw.interface;
    const cwd = std.Io.Dir.cwd();

    removeWork(io, cwd);
    cwd.createDir(io, "work_zig", .default_dir) catch {};

    try cwd.createDir(io, "work_zig/docs", .default_dir);
    try w.print("docs successfully created\n", .{});

    const f = try cwd.createFile(io, "work_zig/output.txt", .{});
    f.close(io);
    try w.print("output.txt successfully created\n", .{});

    try w.print("Filesystem root skipped (D82): creating files there needs administrator rights\n", .{});
    try w.flush();
    removeWork(io, cwd);
}
