// Rosetta Code: Binary search - https://rosettacode.org/wiki/Binary_search
// Adapted from the Rosetta Code Zig solution (GFDL 1.3), updated for Zig 0.17 (std.math.sub / @intFromPtr use and the new Io-based stdout). See ATTRIBUTION.md.
const std = @import("std");
const math = std.math;

// iterative version (RC code block 3)
pub fn binarySearch(comptime T: type, input: []const T, search_value: T) ?usize {
    if (input.len == 0) return null;
    if (@sizeOf(T) == 0) return 0;

    var low: usize = 0;
    var high: usize = input.len - 1;
    return while (low <= high) {
        const mid = ((high - low) / 2) + low;
        const mid_elem: T = input[mid];
        if (mid_elem > search_value)
            high = math.sub(usize, mid, 1) catch break null
        else if (mid_elem < search_value)
            low = mid + 1
        else
            break mid;
    } else null;
}

// recursive version (RC code block 2)
pub fn binarySearchRec(comptime T: type, input: []const T, search_value: T) ?usize {
    return binarySearchInner(T, input, search_value, @intFromPtr(input.ptr));
}

fn binarySearchInner(comptime T: type, input: []const T, search_value: T, start_address: usize) ?usize {
    if (input.len == 0) return null;
    if (@sizeOf(T) == 0) return 0;

    const mid = (input.len - 1) / 2;
    const mid_elem_ptr: *const T = &input[mid];

    return if (mid_elem_ptr.* > search_value)
        binarySearchInner(T, input[0..mid], search_value, start_address)
    else if (mid_elem_ptr.* < search_value)
        binarySearchInner(T, input[mid + 1 .. input.len], search_value, start_address)
    else
        (@intFromPtr(mid_elem_ptr) - start_address) / @sizeOf(T);
}

fn report(w: anytype, x: i32, r: ?usize) !void {
    if (r) |i| {
        try w.print("{d} is at index {d}.\n", .{ x, i });
    } else {
        try w.print("{d} is not found.\n", .{x});
    }
}

pub fn main(init: std.process.Init) !void {
    var buf: [1024]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;
    const a = [_]i32{ -31, 0, 1, 2, 2, 4, 65, 83, 99, 782 };
    try report(w, 2, binarySearch(i32, &a, 2));
    try report(w, 782, binarySearch(i32, &a, 782));
    try report(w, 5, binarySearchRec(i32, &a, 5));
    try report(w, -31, binarySearchRec(i32, &a, -31));
    try w.flush();
}
