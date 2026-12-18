// Rosetta Code: JSON - https://rosettacode.org/wiki/JSON
// Transliterated from main_py.py (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;
    const allocator = init.arena.allocator();

    // Serialize a new data structure (struct fields are written in declaration order).
    const sample = .{ .blue = [_]i32{ 1, 2 }, .ocean = "water" };
    try std.json.Stringify.value(sample, .{}, w);
    try w.writeAll("\n");

    // Load a JSON string into a std.json.Value tree.
    const parsed = try std.json.parseFromSlice(std.json.Value, allocator, "{ \"foo\": 1, \"bar\": [10, \"apples\"] }", .{});
    const data = parsed.value.object;
    try w.print("foo = {d}\n", .{data.get("foo").?.integer});
    try w.writeAll("bar = ");
    try std.json.Stringify.value(data.get("bar").?, .{}, w);
    try w.writeAll("\n");
    try w.flush();
}
