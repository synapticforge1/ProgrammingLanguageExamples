// Rosetta Code: Base64 encode data - https://rosettacode.org/wiki/Base64_encode_data
// Transliterated from main_kt.kt (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");

pub fn main(init: std.process.Init) !void {
    const gpa = init.gpa;
    const data = try std.Io.Dir.cwd().readFileAlloc(init.io, "rsc/favicon.ico", gpa, .limited(1 << 20));
    defer gpa.free(data);

    const encoder = std.base64.standard.Encoder;
    const out = try gpa.alloc(u8, encoder.calcSize(data.len));
    defer gpa.free(out);
    _ = encoder.encode(out, data);

    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;
    try w.print("{s}\n", .{out});
    try w.flush();
}
