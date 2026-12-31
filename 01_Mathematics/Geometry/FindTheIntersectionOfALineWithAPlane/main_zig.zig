// Rosetta Code: Find the intersection of a line with a plane - https://rosettacode.org/wiki/Find_the_intersection_of_a_line_with_a_plane
// Transliterated from main_py.py (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");

fn dot(a: [3]f64, b: [3]f64) f64 {
    return a[0] * b[0] + a[1] * b[1] + a[2] * b[2];
}

fn linePlaneCollision(plane_normal: [3]f64, plane_point: [3]f64, ray_direction: [3]f64, ray_point: [3]f64) ![3]f64 {
    const epsilon = 1e-6;
    const ndotu = dot(plane_normal, ray_direction);
    if (@abs(ndotu) < epsilon) return error.NoIntersection;

    var w: [3]f64 = undefined;
    for (0..3) |i| w[i] = ray_point[i] - plane_point[i];
    const si = -dot(plane_normal, w) / ndotu;
    var psi: [3]f64 = undefined;
    for (0..3) |i| psi[i] = w[i] + si * ray_direction[i] + plane_point[i];
    return psi;
}

pub fn main(init: std.process.Init) !void {
    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;

    // Define plane
    const plane_normal = [3]f64{ 0, 0, 1 };
    const plane_point = [3]f64{ 0, 0, 5 }; // Any point on the plane

    // Define ray
    const ray_direction = [3]f64{ 0, -1, -1 };
    const ray_point = [3]f64{ 0, 0, 10 }; // Any point along the ray

    const psi = try linePlaneCollision(plane_normal, plane_point, ray_direction, ray_point);
    // the result is whole, so one decimal prints it like Python's repr ("5.0"); -0.0 is added to 0.0 to show 0.0
    try w.print("intersection at [{d:.1}, {d:.1}, {d:.1}]\n", .{ psi[0] + 0.0, psi[1] + 0.0, psi[2] + 0.0 });
    try w.flush();
}
