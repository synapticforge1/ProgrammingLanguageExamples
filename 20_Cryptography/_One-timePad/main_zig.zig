// Rosetta Code: One-time pad - https://rosettacode.org/wiki/One-time_pad
// Transliterated from main_c.c (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");

const PAD = "rsc/pad.1tp"; // the task's Wikipedia example pad (never changed)
const COPY = "otp_demo.1tp"; // temporary working copy, deleted at the end
const MESSAGE = "SEND MORE MONEY TO THE OLD MILL AT NOON";

// Keep only the letters A-Z (whitespace and the '-' used mark are ignored).
fn letters(s: []const u8, out: []u8) []u8 {
    var n: usize = 0;
    for (s) |c| {
        const u = std.ascii.toUpper(c);
        if (u >= 'A' and u <= 'Z') {
            out[n] = u;
            n += 1;
        }
    }
    return out[0..n];
}

// Vigenere-style letter addition: sign +1 encrypts, -1 decrypts.
fn shift(text: []const u8, key: []const u8, sign: i32, out: []u8) []u8 {
    for (text, 0..) |c, i| {
        const v = @mod(@as(i32, c) - 65 + sign * (@as(i32, key[i]) - 65), 26);
        out[i] = @intCast(v + 65);
    }
    return out[0..text.len];
}

pub fn main(init: std.process.Init) !void {
    const io = init.io;
    const gpa = init.gpa;
    var buf: [8192]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), io, &buf);
    const w = &fw.interface;
    const cwd = std.Io.Dir.cwd();

    // copy the pad to the temporary file
    const pad = try cwd.readFileAlloc(io, PAD, gpa, .limited(1 << 16));
    defer gpa.free(pad);
    try cwd.writeFile(io, .{ .sub_path = COPY, .data = pad });

    var data = try cwd.readFileAlloc(io, COPY, gpa, .limited(1 << 16));
    var lines: std.ArrayList([]u8) = .empty;
    defer lines.deinit(gpa);
    var it = std.mem.splitScalar(u8, std.mem.trimEnd(u8, data, "\n"), '\n');
    while (it.next()) |l| try lines.append(gpa, @constCast(l));
    var used: usize = 0;
    for (lines.items) |l| {
        if (l.len > 0 and l[0] == '-') used += 1;
    }
    try w.print("Pad copy {s}: {d} lines, {d} used\n", .{ COPY, lines.items.len, used });

    var pbuf: [256]u8 = undefined;
    var kbuf: [256]u8 = undefined;
    var cbuf: [256]u8 = undefined;
    var dbuf: [256]u8 = undefined;
    const plain = letters(MESSAGE, &pbuf);
    try w.print("Message    : {s}\n", .{MESSAGE});
    try w.print("Plaintext  : {s}\n", .{plain});

    // use the next unused pad line and mark it used with '-'
    var idx: usize = 0;
    while (idx < lines.items.len and !(lines.items[idx].len > 0 and lines.items[idx][0] == ' ')) idx += 1;
    lines.items[idx][0] = '-';
    const all = letters(lines.items[idx], &kbuf);
    const key = all[0..plain.len];
    try w.print("Pad line   : {d}\n", .{idx + 1});
    try w.print("Key letters: {s}\n", .{key});
    const cipher = shift(plain, key, 1, &cbuf);
    try w.print("Ciphertext : {s}\n", .{cipher});

    // write the marked copy back, then read it again
    {
        var out: std.ArrayList(u8) = .empty;
        defer out.deinit(gpa);
        for (lines.items) |l| {
            try out.appendSlice(gpa, l);
            try out.append(gpa, '\n');
        }
        try cwd.writeFile(io, .{ .sub_path = COPY, .data = out.items });
    }
    gpa.free(data);
    data = try cwd.readFileAlloc(io, COPY, gpa, .limited(1 << 16));
    defer gpa.free(data);

    try w.print("Pad copy after encryption:\n", .{});
    var it2 = std.mem.splitScalar(u8, std.mem.trimEnd(u8, data, "\n"), '\n');
    while (it2.next()) |l| try w.print("{s}\n", .{std.mem.trimEnd(u8, l, " ")});

    // The receiver's side: the same pad line, now marked used, decrypts the message.
    var it3 = std.mem.splitScalar(u8, std.mem.trimEnd(u8, data, "\n"), '\n');
    var n: usize = 0;
    var line3: []const u8 = "";
    while (it3.next()) |l| : (n += 1) {
        if (n == idx) line3 = l;
    }
    const all2 = letters(line3, &kbuf);
    const dec = shift(cipher, all2[0..cipher.len], -1, &dbuf);
    try w.print("Decrypted  : {s}\n", .{dec});

    try cwd.deleteFile(io, COPY);
    try w.print("Pad copy deleted.\n", .{});
    try w.flush();
}
