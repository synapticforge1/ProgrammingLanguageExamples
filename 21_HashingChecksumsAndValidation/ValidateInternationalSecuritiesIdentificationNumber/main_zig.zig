// Rosetta Code: Validate International Securities Identification Number - https://rosettacode.org/wiki/Validate_International_Securities_Identification_Number
// Transliterated from main_c.c (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");

fn checkIsin(a: []const u8) bool {
    var s: [24]u32 = undefined;
    var j: usize = 0;
    if (a.len != 12) return false;
    for (a, 0..) |c, i| {
        if (c >= '0' and c <= '9') {
            if (i < 2) return false;
            s[j] = c - '0';
            j += 1;
        } else if (c >= 'A' and c <= 'Z') {
            if (i == 11) return false;
            const k: u32 = c - 'A' + 10;
            s[j] = k / 10;
            s[j + 1] = k % 10;
            j += 2;
        } else {
            return false;
        }
    }

    var v: u32 = 0;
    var i: isize = @as(isize, @intCast(j)) - 2;
    while (i >= 0) : (i -= 2) {
        const k = 2 * s[@intCast(i)];
        v += if (k > 9) k - 9 else k;
    }
    i = @as(isize, @intCast(j)) - 1;
    while (i >= 0) : (i -= 2) {
        v += s[@intCast(i)];
    }
    return v % 10 == 0;
}

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;
    const tests = [_][]const u8{ "US0378331005", "US0373831005", "U50378331005", "US03378331005", "AU0000XVGZA3", "AU0000VXGZA3", "FR0000988040" };
    try w.print("[", .{});
    for (tests, 0..) |t, n| {
        if (n > 0) try w.print(", ", .{});
        try w.print("{s}", .{if (checkIsin(t)) "True" else "False"});
    }
    try w.print("]\n", .{});
    try w.flush();
}
