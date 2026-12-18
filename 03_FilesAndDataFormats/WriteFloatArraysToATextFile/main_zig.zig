// Rosetta Code: Write float arrays to a text file - https://rosettacode.org/wiki/Write_float_arrays_to_a_text_file
// Transliterated from main_c.c (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Works in work_zig/ (D82); formatG builds C's %g from Zig's {e} format; removal retries (Windows can briefly hold a deleted file).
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

// Drop trailing zeros (and a bare point) from a decimal string that has a point.
fn strip(s: []const u8) []const u8 {
    if (std.mem.indexOfScalar(u8, s, '.') == null) return s;
    var n = s.len;
    while (n > 0 and s[n - 1] == '0') n -= 1;
    if (n > 0 and s[n - 1] == '.') n -= 1;
    return s[0..n];
}

// C's %.{prec}g: prec significant digits, trailing zeros dropped, exponent form below 1e-4 or from 10^prec.
fn formatG(buf: []u8, v: f64, prec: usize) ![]const u8 {
    var tmp: [64]u8 = undefined;
    const e_form = try std.fmt.bufPrint(&tmp, "{e:.[1]}", .{ v, prec - 1 });
    const epos = std.mem.indexOfScalar(u8, e_form, 'e').?;
    const exp = try std.fmt.parseInt(i32, e_form[epos + 1 ..], 10);
    if (exp < -4 or exp >= @as(i32, @intCast(prec))) {
        const a: u32 = @abs(exp);
        return std.fmt.bufPrint(buf, "{s}e{c}{d:0>2}", .{ strip(e_form[0..epos]), @as(u8, if (exp < 0) '-' else '+'), a });
    }
    var tmp2: [64]u8 = undefined;
    const fixed = try std.fmt.bufPrint(&tmp2, "{d:.[1]}", .{ v, @as(usize, @intCast(@as(i32, @intCast(prec)) - 1 - exp)) });
    const s = strip(fixed);
    @memcpy(buf[0..s.len], s);
    return buf[0..s.len];
}

pub fn main(init: std.process.Init) !void {
    const io = init.io;
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), io, &buf);
    const w = &fw.interface;
    const cwd = std.Io.Dir.cwd();

    removeWork(io, cwd);
    cwd.createDir(io, "work_zig", .default_dir) catch {};

    const x = [4]f64{ 1, 2, 3, 1e11 };
    var data: [512]u8 = undefined;
    var len: usize = 0;
    for (x) |xv| {
        var a: [64]u8 = undefined;
        var b: [64]u8 = undefined;
        const line = try std.fmt.bufPrint(data[len..], "{s}\t{s}\n", .{ try formatG(&a, xv, 3), try formatG(&b, @sqrt(xv), 5) });
        len += line.len;
    }
    try cwd.writeFile(io, .{ .sub_path = "work_zig/sqrt.dat", .data = data[0..len] });

    // check: read the file back and print it
    var rbuf: [512]u8 = undefined;
    const back = try cwd.readFile(io, "work_zig/sqrt.dat", &rbuf);
    try w.writeAll(back);
    try w.flush();
    removeWork(io, cwd);
}
