// Rosetta Code: Golden ratio/Convergence - https://rosettacode.org/wiki/Golden_ratio/Convergence
// Transliterated from main_py.py (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");

// 14 significant digits (D74; the values here are never exact ties), in the form of Python's repr: the digits come from
// "{e:.13}", then trailing zeros are dropped and the exponent is written with two digits
fn fmt(x: f64, out: []u8) []const u8 {
    var tmp: [64]u8 = undefined;
    const s = std.fmt.bufPrint(&tmp, "{e:.13}", .{@abs(x)}) catch unreachable;
    const ei = std.mem.indexOfScalar(u8, s, 'e').?;
    const e = std.fmt.parseInt(i32, s[ei + 1 ..], 10) catch unreachable;
    var digits: [16]u8 = undefined;
    var nd: usize = 0;
    for (s[0..ei]) |c| {
        if (c != '.') {
            digits[nd] = c;
            nd += 1;
        }
    }
    while (nd > 1 and digits[nd - 1] == '0') nd -= 1;
    const d = digits[0..nd];
    const neg = if (x < 0) "-" else "";
    const ae: u32 = @abs(e);
    if (e < -4 or e >= 16) {
        const rest: []const u8 = if (nd > 1) d[1..] else "";
        const dot: []const u8 = if (nd > 1) "." else "";
        return std.fmt.bufPrint(out, "{s}{c}{s}{s}e{c}{d:0>2}", .{ neg, d[0], dot, rest, @as(u8, if (e < 0) '-' else '+'), ae }) catch unreachable;
    }
    if (e < 0) {
        const zeros = "0000";
        return std.fmt.bufPrint(out, "{s}0.{s}{s}", .{ neg, zeros[0 .. ae - 1], d }) catch unreachable;
    }
    const ue: usize = @intCast(e);
    if (nd <= ue + 1) {
        const zeros = "0000000000000000";
        return std.fmt.bufPrint(out, "{s}{s}{s}.0", .{ neg, d, zeros[0 .. ue + 1 - nd] }) catch unreachable;
    }
    return std.fmt.bufPrint(out, "{s}{s}.{s}", .{ neg, d[0 .. ue + 1], d[ue + 1 ..] }) catch unreachable;
}

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;
    var old_phi: f64 = 1.0;
    var phi: f64 = 1.0;
    var iters: u32 = 0;
    const limit: f64 = 1e-5;
    while (true) {
        phi = 1.0 + 1.0 / old_phi;
        iters += 1;
        if (@abs(phi - old_phi) <= limit) break;
        old_phi = phi;
    }
    var b1: [64]u8 = undefined;
    try w.print("Final value of phi : {s}\n", .{fmt(phi, &b1)});
    const actual_phi = (1.0 + @sqrt(5.0)) / 2.0;
    try w.print("Number of iterations : {d}\n", .{iters});
    var b2: [64]u8 = undefined;
    try w.print("Error (approx) : {s}\n", .{fmt(phi - actual_phi, &b2)});
    try w.flush();
}
