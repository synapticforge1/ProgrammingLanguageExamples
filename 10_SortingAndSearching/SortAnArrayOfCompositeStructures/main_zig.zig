// Rosetta Code: Sort an array of composite structures - https://rosettacode.org/wiki/Sort_an_array_of_composite_structures
// Transliterated from main_rs.rs (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");

const Employee = struct { name: []const u8, category: []const u8 };

fn byName(_: void, a: Employee, b: Employee) bool {
    return std.mem.lessThan(u8, a.name, b.name);
}

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;
    var employees = [_]Employee{
        .{ .name = "David", .category = "Manager" }, .{ .name = "Alice", .category = "Sales" },
        .{ .name = "Joanna", .category = "Director" }, .{ .name = "Henry", .category = "Admin" },
        .{ .name = "Tim", .category = "Sales" }, .{ .name = "Juan", .category = "Admin" },
    };
    std.mem.sort(Employee, &employees, {}, byName);
    for (employees) |e| try w.print("{s: <6} : {s}\n", .{ e.name, e.category });
    try w.flush();
}
