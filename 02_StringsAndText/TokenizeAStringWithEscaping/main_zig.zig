// Rosetta Code: Tokenize a string with escaping - https://rosettacode.org/wiki/Tokenize_a_string_with_escaping
// Transliterated from main_rs.rs (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");

const SEPARATOR: u8 = '|';
const ESCAPE: u8 = '^';
const STRING = "one^|uno||three^^^^|four^^^|^cuatro|";

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;

    var out: std.ArrayList(u8) = .empty;
    const gpa = init.gpa;
    try out.append(gpa, '[');
    try out.append(gpa, '\'');
    var i: usize = 0;
    while (i < STRING.len) : (i += 1) {
        const ch = STRING[i];
        if (ch == SEPARATOR) {
            try out.appendSlice(gpa, "', '");
        } else if (ch == ESCAPE) {
            if (i + 1 < STRING.len) {
                i += 1;
                try out.append(gpa, STRING[i]);
            }
        } else {
            try out.append(gpa, ch);
        }
    }
    try out.appendSlice(gpa, "']");
    try w.print("{s}\n", .{out.items});
    try w.flush();
}
