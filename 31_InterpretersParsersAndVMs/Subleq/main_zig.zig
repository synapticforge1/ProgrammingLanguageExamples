// Rosetta Code: Subleq - https://rosettacode.org/wiki/Subleq
// Transliterated from main_py.py (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;
    const gpa = init.gpa;

    // rsc/subleqCode.txt: the number of words, then the words
    const text = try std.Io.Dir.cwd().readFileAlloc(init.io, "rsc/subleqCode.txt", gpa, .unlimited);
    defer gpa.free(text);
    var a: std.ArrayList(i32) = .empty;
    defer a.deinit(gpa);
    var words = std.mem.tokenizeAny(u8, text, " \t\r\n");
    _ = words.next(); // the count
    while (words.next()) |word| try a.append(gpa, try std.fmt.parseInt(i32, word, 10));

    const mem = a.items;
    var i: i32 = 0;
    while (i >= 0) {
        const ip: usize = @intCast(i);
        if (mem[ip] == -1) {
            // input: no stdin is given, so an end of input stores -1
            mem[@intCast(mem[ip + 1])] = -1;
        } else if (mem[ip + 1] == -1) {
            try w.writeByte(@intCast(mem[@intCast(mem[ip])]));
        } else {
            const b: usize = @intCast(mem[ip + 1]);
            mem[b] -= mem[@intCast(mem[ip])];
            if (mem[b] <= 0) {
                i = mem[ip + 2];
                continue;
            }
        }
        i += 3;
    }
    try w.flush();
}
