// Rosetta Code: CSV data manipulation - https://rosettacode.org/wiki/CSV_data_manipulation
// Transliterated from main_go.go (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Works in work_zig/ on a copy of rsc/data.csv (D82); removal retries (Windows can briefly hold a deleted file).
const std = @import("std");

// Windows can briefly hold a deleted file, so removal retries.
fn removeWork(io: std.Io, cwd: std.Io.Dir) !void {
    var i: usize = 0;
    while (i < 50) : (i += 1) {
        cwd.deleteTree(io, "work_zig") catch {};
        cwd.access(io, "work_zig", .{}) catch return;
        io.sleep(.fromMilliseconds(20), .awake) catch {};
    }
    cwd.deleteTree(io, "work_zig") catch return error.CannotRemoveWork;
}

// sum of a row of integers, or "NA" when a cell is not a number
fn sumRow(line: []const u8) ?i64 {
    var total: i64 = 0;
    var cells = std.mem.splitScalar(u8, line, ',');
    while (cells.next()) |cell| {
        const x = std.fmt.parseInt(i64, std.mem.trim(u8, cell, " \r"), 10) catch return null;
        total += x;
    }
    return total;
}

pub fn main(init: std.process.Init) !void {
    const io = init.io;
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), io, &buf);
    const w = &fw.interface;
    const cwd = std.Io.Dir.cwd();

    try removeWork(io, cwd);
    cwd.createDir(io, "work_zig", .default_dir) catch {};

    var ibuf: [4096]u8 = undefined;
    const sample = try cwd.readFile(io, "rsc/data.csv", &ibuf);
    try cwd.writeFile(io, .{ .sub_path = "work_zig/data.csv", .data = sample });

    var rbuf: [4096]u8 = undefined;
    const text = try cwd.readFile(io, "work_zig/data.csv", &rbuf);

    var obuf: [4096]u8 = undefined;
    var olen: usize = 0;
    var lines = std.mem.splitScalar(u8, std.mem.trim(u8, text, "\r\n"), '\n');
    var first = true;
    while (lines.next()) |raw| {
        const line = std.mem.trimEnd(u8, raw, "\r");
        const extra = if (first) blk: {
            break :blk try std.fmt.bufPrint(obuf[olen + line.len + 1 ..], "SUM", .{});
        } else if (sumRow(line)) |s| blk: {
            break :blk try std.fmt.bufPrint(obuf[olen + line.len + 1 ..], "{d}", .{s});
        } else blk: {
            break :blk try std.fmt.bufPrint(obuf[olen + line.len + 1 ..], "NA", .{});
        };
        first = false;
        @memcpy(obuf[olen .. olen + line.len], line);
        obuf[olen + line.len] = ',';
        olen += line.len + 1 + extra.len;
        obuf[olen] = '\n';
        olen += 1;
    }
    try cwd.writeFile(io, .{ .sub_path = "work_zig/data_revised.csv", .data = obuf[0..olen] });

    const out = try cwd.readFile(io, "work_zig/data_revised.csv", &rbuf);
    try w.writeAll(out);
    try w.flush();
    try removeWork(io, cwd);
}
