// Rosetta Code: Reflection/Get source - https://rosettacode.org/wiki/Reflection/Get_source
// Transliterated from main_go.go (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Zig has no run-time reflection, but the builtin @src() gives the file, function name and line of the place it is written
// (a line inside the function, not its first line).
const std = @import("std");

fn someFunc(w: *std.Io.Writer) !void {
    const src = @src();
    try w.print("Name of function : {s}\n", .{src.fn_name});
    try w.print("Name of file     : {s}\n", .{std.fs.path.basename(src.file)});
    try w.print("Line number      : {d}\n", .{src.line});
}

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;
    try someFunc(w);
    try w.flush();
}
