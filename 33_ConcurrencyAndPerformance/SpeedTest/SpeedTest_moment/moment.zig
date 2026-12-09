const print = @import("std").debug.print;

pub export fn mom(w: f64, l: f64) f64 {
    return (w * l * l) / 8.0;
}

pub fn main() void {
    print("{}", .{mom(100.0, 10.0)});
}