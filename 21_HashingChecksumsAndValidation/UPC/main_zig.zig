// Rosetta Code: UPC - https://rosettacode.org/wiki/UPC
// Transliterated from main_ts.ts (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");

// Left-hand patterns for the digits 0..9; the right-hand ones have spaces and hashes swapped.
const left_digits = [10][]const u8{
    "   ## #", "  ##  #", "  #  ##", " #### #", " #   ##",
    " ##   #", " # ####", " ### ##", " ## ###", "   # ##",
};

const end_sentinel = "# #";
const mid_sentinel = " # # ";

const Result = struct { valid: bool, count: usize };

fn lookup(part: []const u8, right: bool) ?u8 {
    if (part.len != 7) return null;
    for (left_digits, 0..) |pat, d| {
        var same = true;
        for (pat, part) |p, c| {
            const want: u8 = if (right) (if (p == ' ') '#' else ' ') else p;
            if (want != c) same = false;
        }
        if (same) return @intCast(d);
    }
    return null;
}

fn take(s: []const u8, pos: usize, len: usize) []const u8 {
    return if (pos + len <= s.len) s[pos .. pos + len] else s[0..0];
}

fn decode(candidate: []const u8, output: *[12]u8) Result {
    var pos: usize = 0;
    var n: usize = 0;
    if (!std.mem.eql(u8, take(candidate, pos, end_sentinel.len), end_sentinel)) return .{ .valid = false, .count = n };
    pos += end_sentinel.len;

    for (0..6) |_| {
        const d = lookup(take(candidate, pos, 7), false) orelse return .{ .valid = false, .count = n };
        output[n] = d;
        n += 1;
        pos += 7;
    }

    if (!std.mem.eql(u8, take(candidate, pos, mid_sentinel.len), mid_sentinel)) return .{ .valid = false, .count = n };
    pos += mid_sentinel.len;

    for (0..6) |_| {
        const d = lookup(take(candidate, pos, 7), true) orelse return .{ .valid = false, .count = n };
        output[n] = d;
        n += 1;
        pos += 7;
    }

    if (!std.mem.eql(u8, take(candidate, pos, end_sentinel.len), end_sentinel)) return .{ .valid = false, .count = n };

    var sum: u32 = 0;
    for (output[0..n], 0..) |v, i| sum += if (i % 2 == 0) @as(u32, v) * 3 else v;
    return .{ .valid = sum % 10 == 0, .count = n };
}

fn printList(w: anytype, digits: []const u8) !void {
    try w.print("[", .{});
    for (digits, 0..) |d, i| try w.print("{s}{d}", .{ if (i == 0) "" else ", ", d });
    try w.print("]", .{});
}

fn decodeUpc(w: anytype, input: []const u8) !void {
    var buf: [12]u8 = undefined;
    const candidate = std.mem.trim(u8, input, " ");
    const r = decode(candidate, &buf);
    if (r.valid) {
        try printList(w, buf[0..r.count]);
        try w.print("\n", .{});
        return;
    }
    var rev: [256]u8 = undefined;
    for (candidate, 0..) |c, i| rev[candidate.len - 1 - i] = c;
    const rr = decode(rev[0..candidate.len], &buf);
    if (rr.valid) {
        try printList(w, buf[0..rr.count]);
        try w.print(" Upside down\n", .{});
    } else if (rr.count == 12) {
        try w.print("Invalid checksum\n", .{});
    } else {
        try w.print("Invalid digit(s)\n", .{});
    }
}

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;

    const barcodes = [_][]const u8{
        "         # #   # ##  #  ## #   ## ### ## ### ## #### # # # ## ##  #   #  ##  ## ###  # ##  ## ### #  # #       ",
        "        # # #   ##   ## # #### #   # ## #   ## #   ## # # # ###  # ###  ##  ## ###  # #  ### ###  # # #         ",
        "         # #    # # #  ###  #   #    # #  #   #    # # # # ## #   ## #   ## #   ##   # # #### ### ## # #         ",
        "       # # ##  ## ##  ##   #  #   #  # ###  # ##  ## # # #   ## ##  #  ### ## ## #   # #### ## #   # #        ",
        "         # # ### ## #   ## ## ###  ##  # ##   #   # ## # # ### #  ## ##  #    # ### #  ## ##  #      # #          ",
        "          # #  #   # ##  ##  #   #   #  # ##  ##  #   # # # # #### #  ##  # #### #### # #  ##  # #### # #         ",
        "         # #  #  ##  ##  # #   ## ##   # ### ## ##   # # # #  #   #   #  #  ### # #    ###  # #  #   # #        ",
        "        # # #    # ##  ##   #  # ##  ##  ### #   #  # # # ### ## ## ### ## ### ### ## #  ##  ### ## # #         ",
        "         # # ### ##   ## # # #### #   ## # #### # #### # # #   #  # ###  #    # ###  # #    # ###  # # #       ",
        "        # # # #### ##   # #### # #   ## ## ### #### # # # #  ### # ###  ###  # # ###  #    # #  ### # #         ",
    };
    for (barcodes) |barcode| try decodeUpc(w, barcode);
    try w.flush();
}
