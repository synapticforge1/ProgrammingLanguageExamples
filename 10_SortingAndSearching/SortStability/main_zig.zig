// Rosetta Code: Sort stability - https://rosettacode.org/wiki/Sort_stability
// Transliterated from main_c.c (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");

const Rec = struct { country: []const u8, city: []const u8 };

fn byCity(_: void, a: Rec, b: Rec) bool {
    return std.mem.lessThan(u8, a.city, b.city);
}

fn byCountry(_: void, a: Rec, b: Rec) bool {
    return std.mem.lessThan(u8, a.country, b.country);
}

fn show(w: *std.Io.Writer, title: []const u8, rows: []const Rec) !void {
    try w.print("{s}\n", .{title});
    for (rows) |r| try w.print("{s} {s}\n", .{ r.country, r.city });
}

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;

    const country_city = [_]Rec{
        .{ .country = "UK", .city = "London" },
        .{ .country = "US", .city = "New York" },
        .{ .country = "US", .city = "Birmingham" },
        .{ .country = "UK", .city = "Birmingham" },
    };
    // std.mem.sort is a stable (block) sort; std.mem.sortUnstable is not
    var city_sorted = country_city;
    std.mem.sort(Rec, &city_sorted, {}, byCity);
    var country_sorted = country_city;
    std.mem.sort(Rec, &country_sorted, {}, byCountry);

    try show(w, "Original:", &country_city);
    try w.writeAll("\n");
    try show(w, "When sorted by city:", &city_sorted);
    try w.writeAll("\n");
    try show(w, "When sorted by country:", &country_sorted);
    try w.flush();
}
