// Rosetta Code: Write entire file - https://rosettacode.org/wiki/Write_entire_file
// Transliterated from main_py.py (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D82): works in a fresh work_zig/ folder and removes it at the end, so the example folder stays unchanged. Retries removal (Windows can briefly hold a deleted file).
const std = @import("std");

// Remove the work folder, retrying while it still exists (Windows can briefly hold a deleted file).
fn removeWork(io: std.Io, cwd: std.Io.Dir) !void {
    var i: usize = 0;
    while (i < 50) : (i += 1) {
        cwd.deleteTree(io, "work_zig") catch {};
        if (cwd.openDir(io, "work_zig", .{})) |d| {
            d.close(io);
        } else |_| return;
        try io.sleep(.fromMilliseconds(20), .awake);
    }
    return error.CannotRemove;
}

pub fn main(init: std.process.Init) !void {
    const io = init.io;
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), io, &buf);
    const w = &fw.interface;
    const cwd = std.Io.Dir.cwd();

    try removeWork(io, cwd);
    try cwd.createDirPath(io, "work_zig");

    const old_text = "Old content, longer than the new text.";
    try cwd.writeFile(io, .{ .sub_path = "work_zig/filename.txt", .data = old_text });
    try w.print("wrote filename.txt ({d} bytes)\n", .{old_text.len});

    const new_text = "Sample text.";
    try cwd.writeFile(io, .{ .sub_path = "work_zig/filename.txt", .data = new_text });
    try w.print("overwrote filename.txt ({d} bytes)\n", .{new_text.len});

    var rb: [128]u8 = undefined;
    const back = try cwd.readFile(io, "work_zig/filename.txt", &rb);
    try w.print("read back: {s}\n", .{back});
    try w.flush();
    try removeWork(io, cwd);
}
