const std = @import("std");

pub fn main() !void {
    const stdout = std.io.getStdOut().writer();
    var st = try std.time.Timer.start();
    for (1..100000 + 1) |i| {
        try stdout.print("{} ", .{i});
    }
    try stdout.print("\n", .{});
    try stdout.print("{}", .{std.fmt.fmtDuration(st.read())});
}
