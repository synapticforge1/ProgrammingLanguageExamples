const std = @import("std");
pub fn main() !void {
    var t = try std.time.Timer.start();
    std.time.sleep(std.time.ns_per_s * 5);
    std.debug.print("{}\n", .{std.fmt.fmtDuration(t.read())});
}
