// Rosetta Code: Rename a file - https://rosettacode.org/wiki/Rename_a_file
// Transliterated from main_py.py (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D82): works in a fresh work_zig/ copy of docs/ (removed at the end) so the folder stays unchanged, and skips the filesystem root (needs administrator rights). Windows can briefly lock a just-written directory, so a failed rename is retried. Removal of the work folder is retried too (Windows can briefly hold a deleted file).
const std = @import("std");

// Remove the work folder, retrying while it is still there (Windows can briefly hold a deleted file).
fn removeWork(io: std.Io, cwd: std.Io.Dir) !void {
    var attempt: usize = 0;
    while (attempt < 50) : (attempt += 1) {
        cwd.deleteTree(io, "work_zig") catch {};
        var present = true;
        cwd.access(io, "work_zig", .{}) catch {
            present = false;
        };
        if (!present) return;
        try io.sleep(.fromMilliseconds(20), .awake);
    }
    return error.CannotRemoveWork;
}

pub fn main(init: std.process.Init) !void {
    const io = init.io;
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), io, &buf);
    const w = &fw.interface;
    const cwd = std.Io.Dir.cwd();

    try removeWork(io, cwd);
    try cwd.createDirPath(io, "work_zig/docs");
    try cwd.copyFile("docs/input.txt", cwd, "work_zig/docs/input.txt", io, .{});

    try cwd.rename("work_zig/docs/input.txt", cwd, "work_zig/docs/output.txt", io);
    try w.print("Renamed docs/input.txt to docs/output.txt\n", .{});
    var attempt: usize = 0;
    while (true) : (attempt += 1) {
        cwd.rename("work_zig/docs", cwd, "work_zig/mydocs", io) catch |e| {
            if (attempt >= 99) return e;
            try io.sleep(.fromMilliseconds(20), .awake);
            continue;
        };
        break;
    }
    try w.print("Renamed docs to mydocs\n", .{});
    var exists = true;
    cwd.access(io, "work_zig/mydocs/output.txt", .{}) catch {
        exists = false;
    };
    try w.print("mydocs/output.txt exists: {}\n", .{exists});
    try removeWork(io, cwd);
    try w.print("Filesystem root: skipped (needs administrator rights)\n", .{});
    try w.flush();
}
