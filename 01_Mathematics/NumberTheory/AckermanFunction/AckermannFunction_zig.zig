fn ack(m: u64, n: u64) u64 {
    if (m == 0) {return n + 1;}
    else if (n == 0) {return ack(m - 1, 1);}
    else {return ack(m - 1, ack(m, n - 1));}}
pub fn main() void {
    for (0..4+1) |m| {
        for (0..5 - m) |n| {
            @import("std").debug.print("A({},{}) = {}\n", .{ m, n, ack(m, n) });}}}