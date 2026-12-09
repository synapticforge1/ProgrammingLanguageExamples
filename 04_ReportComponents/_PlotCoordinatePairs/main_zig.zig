// Rosetta Code: Plot coordinate pairs - https://rosettacode.org/wiki/Plot_coordinate_pairs
// Transliterated from main_c.c (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");

const x = [_]i32{ 0, 1, 2, 3, 4, 5, 6, 7, 8, 9 };
// y in tenths: 2.7, 2.8, 31.4, 38.1, 58.0, 76.2, 100.5, 130.0, 149.3, 180.0
const y10 = [_]i32{ 27, 28, 314, 381, 580, 762, 1005, 1300, 1493, 1800 };

fn py(y: i32) i32 {
    return 260 - @divTrunc(y * 12 + 50, 100);
}

fn plot(w: *std.Io.Writer) !void {
    try w.print("<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"400\" height=\"300\" viewBox=\"0 0 400 300\">\n", .{});
    try w.print("<rect width=\"400\" height=\"300\" fill=\"white\"/>\n", .{});
    try w.print("<line x1=\"40\" y1=\"260\" x2=\"380\" y2=\"260\" stroke=\"black\"/>\n", .{});
    try w.print("<line x1=\"40\" y1=\"260\" x2=\"40\" y2=\"20\" stroke=\"black\"/>\n", .{});
    for (x) |xi| try w.print("<text x=\"{d}\" y=\"276\" font-size=\"11\" text-anchor=\"middle\">{d}</text>\n", .{ 40 + 36 * xi, xi });
    var v: i32 = 0;
    while (v <= 200) : (v += 50)
        try w.print("<text x=\"34\" y=\"{d}\" font-size=\"11\" text-anchor=\"end\">{d}</text>\n", .{ 260 - @divTrunc(v * 12, 10) + 4, v });
    try w.print("<polyline fill=\"none\" stroke=\"blue\" points=\"", .{});
    for (x, 0..) |xi, i| try w.print("{s}{d},{d}", .{ if (i == 0) "" else " ", 40 + 36 * xi, py(y10[i]) });
    try w.print("\"/>\n", .{});
    for (x, 0..) |xi, i| try w.print("<circle cx=\"{d}\" cy=\"{d}\" r=\"3\" fill=\"red\"/>\n", .{ 40 + 36 * xi, py(y10[i]) });
    try w.print("</svg>\n", .{});
}

pub fn main(init: std.process.Init) !void {
    var svg: [4096]u8 = undefined;
    var sw: std.Io.Writer = .fixed(&svg);
    try plot(&sw);
    try std.Io.Dir.cwd().writeFile(init.io, .{ .sub_path = "plot.svg", .data = sw.buffered() });

    var buf: [256]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;
    try w.print("Wrote plot.svg with {d} points\n", .{x.len});
    try w.flush();
}
