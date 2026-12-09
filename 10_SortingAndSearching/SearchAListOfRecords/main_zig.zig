// Rosetta Code: Search a list of records - https://rosettacode.org/wiki/Search_a_list_of_records
// Transliterated from main_c.c (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");

const City = struct { name: []const u8, population: f64 };

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;
    const cities = [_]City{
        .{ .name = "Lagos", .population = 21.0 },
        .{ .name = "Cairo", .population = 15.2 },
        .{ .name = "Kinshasa-Brazzaville", .population = 11.3 },
        .{ .name = "Greater Johannesburg", .population = 7.55 },
        .{ .name = "Mogadishu", .population = 5.85 },
        .{ .name = "Khartoum-Omdurman", .population = 4.98 },
        .{ .name = "Dar Es Salaam", .population = 4.7 },
        .{ .name = "Alexandria", .population = 4.58 },
        .{ .name = "Abidjan", .population = 4.4 },
        .{ .name = "Casablanca", .population = 3.98 },
    };
    for (cities, 0..) |c, i| {
        if (std.mem.eql(u8, c.name, "Dar Es Salaam")) {
            try w.print("{d}\n", .{i});
            break;
        }
    }
    for (cities) |c| {
        if (c.population < 5) {
            try w.print("{s}\n", .{c.name});
            break;
        }
    }
    for (cities) |c| {
        if (c.name[0] == 'A') {
            try w.print("{d}\n", .{c.population});
            break;
        }
    }
    try w.flush();
}
