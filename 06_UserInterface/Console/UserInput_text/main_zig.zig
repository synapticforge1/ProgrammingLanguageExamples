// Rosetta Code: User input/Text - https://rosettacode.org/wiki/User_input/Text
// Transliterated from main_py.py (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");

pub fn main(init: std.process.Init) !void {
    var wbuf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &wbuf);
    const w = &fw.interface;
    var rbuf: [256]u8 = undefined;
    var fr: std.Io.File.Reader = .init(.stdin(), init.io, &rbuf);
    const r = &fr.interface;

    try w.writeAll("Enter a Number: ");
    try w.flush();
    const nline = (try r.takeDelimiter('\n')) orelse "";
    const number = std.fmt.parseInt(i64, std.mem.trim(u8, nline, " \t\r\n"), 10) catch {
        try w.writeAll("Error: Please enter a valid integer for the number.\n");
        try w.flush();
        return;
    };

    try w.writeAll("Enter a String: ");
    try w.flush();
    const sline = (try r.takeDelimiter('\n')) orelse "";
    const string = std.mem.trimEnd(u8, sline, "\r");

    try w.print("\n--- Results ---\nYour input:\n {d} {s}\n", .{ number, string });
    try w.flush();
}
