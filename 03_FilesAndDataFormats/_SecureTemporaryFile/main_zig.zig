// Rosetta Code: Secure temporary file - https://rosettacode.org/wiki/Secure_temporary_file
// Transliterated from main_c.c (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Zig has no mkstemp: the file is created in the temp folder with `.exclusive = true` under a random name, and a name collision picks a new name.
const std = @import("std");

pub fn main(init: std.process.Init) !void {
    const io = init.io;
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), io, &buf);
    const w = &fw.interface;
    const cwd = std.Io.Dir.cwd();

    const tmp = init.environ_map.get("TEMP") orelse init.environ_map.get("TMPDIR") orelse "/tmp";
    var path_buf: [600]u8 = undefined;
    var path: []const u8 = "";
    var file: ?std.Io.File = null;
    var tries: usize = 0;
    while (file == null and tries < 100) : (tries += 1) {
        var rnd: [4]u8 = undefined;
        io.random(&rnd);
        path = try std.fmt.bufPrint(&path_buf, "{s}/example_{x}.tmp", .{ tmp, rnd });
        file = cwd.createFile(io, path, .{ .read = true, .exclusive = true }) catch |e| switch (e) {
            error.PathAlreadyExists => null,
            else => return e,
        };
    }
    const f = file orelse return error.CannotCreateTemporaryFile;

    const exists_after_create = if (cwd.access(io, path, .{})) true else |_| false;
    try w.print("Temporary file created exclusively - Exists: {}\n", .{exists_after_create});

    const text = "Hello, temporary file";
    try f.writePositionalAll(io, text, 0);
    var back: [64]u8 = undefined;
    const n = try f.readPositionalAll(io, &back, 0);
    try w.print("Wrote and read back: {s}\n", .{back[0..n]});
    f.close(io);

    try cwd.deleteFile(io, path);
    const exists_after_delete = if (cwd.access(io, path, .{})) true else |_| false;
    try w.print("Cleanup Check - Exists: {}\n", .{exists_after_delete});
    try w.flush();
}
