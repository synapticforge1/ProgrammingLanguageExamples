// Rosetta Code: Machine code - https://rosettacode.org/wiki/Machine_code
// Transliterated from main_c.c (Rosetta Code has no Zig solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const std = @import("std");

extern "kernel32" fn VirtualAlloc(addr: ?*anyopaque, size: usize, alloc_type: u32, protect: u32) callconv(.winapi) ?*anyopaque;
extern "kernel32" fn VirtualFree(addr: *anyopaque, size: usize, free_type: u32) callconv(.winapi) c_int;

// mov eax, ecx ; add eax, edx ; ret   (Windows x64: arguments in ECX, EDX)
const code = [_]u8{ 0x89, 0xC8, 0x01, 0xD0, 0xC3 };

pub fn main(init: std.process.Init) !void {
    const buf = VirtualAlloc(null, code.len, 0x1000 | 0x2000, 0x40) orelse return error.AllocFailed; // MEM_COMMIT|MEM_RESERVE, PAGE_EXECUTE_READWRITE
    const dst: [*]u8 = @ptrCast(buf);
    @memcpy(dst[0..code.len], &code);
    const f: *const fn (c_int, c_int) callconv(.c) c_int = @ptrCast(buf);
    const c = f(7, 12);
    _ = VirtualFree(buf, 0, 0x8000); // MEM_RELEASE
    var obuf: [64]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &obuf);
    const w = &fw.interface;
    try w.print("{d}\n", .{c});
    try w.flush();
}
