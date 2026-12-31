// Rosetta Code: Compiler/virtual machine interpreter - https://rosettacode.org/wiki/Compiler/virtual_machine_interpreter
// Adapted from the Rosetta Code Zig solution (GFDL 1.3), updated for Zig 0.17 (reads argv[1] or rsc/input.txt, not stdin; output goes to a stdout writer). See ATTRIBUTION.md.
const std = @import("std");

pub const VirtualMachine = struct {
    allocator: std.mem.Allocator,
    stack: [stack_size]i32,
    program: std.ArrayList(u8),
    sp: usize, // stack pointer
    pc: usize, // program counter
    string_pool: std.ArrayList([]const u8), // all the strings in the program
    globals: std.ArrayList(i32), // all the variables in the program, they are global
    output: *std.Io.Writer, // where prts/prti/prtc write

    const Self = @This();
    const stack_size = 32; // Can be arbitrarily increased/decreased as long as we have enough.
    const word_size = @sizeOf(i32);

    pub fn init(
        allocator: std.mem.Allocator,
        program: std.ArrayList(u8),
        string_pool: std.ArrayList([]const u8),
        globals: std.ArrayList(i32),
        output: *std.Io.Writer,
    ) Self {
        return VirtualMachine{
            .allocator = allocator,
            .stack = @splat(std.math.maxInt(i32)),
            .program = program,
            .sp = 0,
            .pc = 0,
            .string_pool = string_pool,
            .globals = globals,
            .output = output,
        };
    }

    pub fn interp(self: *Self) !void {
        while (true) : (self.pc += 1) {
            switch (@as(Op, @enumFromInt(self.program.items[self.pc]))) {
                .push => self.push(self.unpackInt()),
                .store => self.globals.items[@intCast(self.unpackInt())] = self.pop(),
                .fetch => self.push(self.globals.items[@intCast(self.unpackInt())]),
                .jmp => self.pc = @intCast(self.unpackInt() - 1),
                .jz => {
                    if (self.pop() == 0) {
                        // -1 because `while` increases it with every iteration.
                        // This doesn't allow to jump to location 0 because we use `usize` for `pc`,
                        // just arbitrary implementation limitation.
                        self.pc = @intCast(self.unpackInt() - 1);
                    } else {
                        self.pc += word_size;
                    }
                },
                .prts => try self.out("{s}", .{self.string_pool.items[@intCast(self.pop())]}),
                .prti => try self.out("{d}", .{self.pop()}),
                .prtc => try self.out("{c}", .{@as(u8, @intCast(self.pop()))}),
                .lt => self.binOp(lt),
                .le => self.binOp(le),
                .gt => self.binOp(gt),
                .ge => self.binOp(ge),
                .eq => self.binOp(eq),
                .ne => self.binOp(ne),
                .add => self.binOp(add),
                .mul => self.binOp(mul),
                .sub => self.binOp(sub),
                .div => self.binOp(div),
                .mod => self.binOp(mod),
                .@"and" => self.binOp(@"and"),
                .@"or" => self.binOp(@"or"),
                .not => self.push(@intFromBool(self.pop() == 0)),
                .neg => self.push(-self.pop()),
                .halt => break,
            }
        }
    }

    fn push(self: *Self, n: i32) void {
        self.sp += 1;
        self.stack[self.sp] = n;
    }

    fn pop(self: *Self) i32 {
        std.debug.assert(self.sp != 0);
        self.sp -= 1;
        return self.stack[self.sp + 1];
    }

    fn unpackInt(self: *Self) i32 {
        const arg = std.mem.readInt(i32, self.program.items[self.pc + 1 ..][0..word_size], .little);
        self.pc += word_size;
        return arg;
    }

    pub fn out(self: *Self, comptime format: []const u8, args: anytype) !void {
        try self.output.print(format, args);
    }

    fn binOp(self: *Self, func: *const fn (a: i32, b: i32) i32) void {
        const a = self.pop();
        const b = self.pop();
        // Note that arguments are in reversed order because this is how we interact with
        // push/pop operations of the stack.
        const result = func(b, a);
        self.push(result);
    }

    fn lt(a: i32, b: i32) i32 {
        return @intFromBool(a < b);
    }
    fn le(a: i32, b: i32) i32 {
        return @intFromBool(a <= b);
    }
    fn gt(a: i32, b: i32) i32 {
        return @intFromBool(a > b);
    }
    fn ge(a: i32, b: i32) i32 {
        return @intFromBool(a >= b);
    }
    fn eq(a: i32, b: i32) i32 {
        return @intFromBool(a == b);
    }
    fn ne(a: i32, b: i32) i32 {
        return @intFromBool(a != b);
    }
    fn add(a: i32, b: i32) i32 {
        return a + b;
    }
    fn sub(a: i32, b: i32) i32 {
        return a - b;
    }
    fn mul(a: i32, b: i32) i32 {
        return a * b;
    }
    fn div(a: i32, b: i32) i32 {
        return @divTrunc(a, b);
    }
    fn mod(a: i32, b: i32) i32 {
        return @mod(a, b);
    }
    fn @"or"(a: i32, b: i32) i32 {
        return @intFromBool((a != 0) or (b != 0));
    }
    fn @"and"(a: i32, b: i32) i32 {
        return @intFromBool((a != 0) and (b != 0));
    }
};

pub fn main(init: std.process.Init) !void {
    const allocator = init.arena.allocator();

    const args = try init.minimal.args.toSlice(allocator);
    const file_name: []const u8 = if (args.len > 1) args[1] else "rsc/input.txt";
    const input_content = try std.Io.Dir.cwd().readFileAlloc(init.io, file_name, allocator, .unlimited);

    var buf: [4096]u8 = undefined;
    var fw: std.Io.File.Writer = .init(.stdout(), init.io, &buf);
    const w = &fw.interface;

    var string_pool: std.ArrayList([]const u8) = .empty;
    var globals: std.ArrayList(i32) = .empty;
    const bytecode = try loadBytecode(allocator, input_content, &string_pool, &globals);
    var vm = VirtualMachine.init(allocator, bytecode, string_pool, globals, w);
    try vm.interp();
    try w.flush();
}

pub const Op = enum(u8) {
    fetch,
    store,
    push,
    add,
    sub,
    mul,
    div,
    mod,
    lt,
    gt,
    le,
    ge,
    eq,
    ne,
    @"and",
    @"or",
    neg,
    not,
    jmp,
    jz,
    prtc,
    prts,
    prti,
    halt,

    const from_string = std.StaticStringMap(Op).initComptime(.{
        .{ "fetch", .fetch },
        .{ "store", .store },
        .{ "push", .push },
        .{ "add", .add },
        .{ "sub", .sub },
        .{ "mul", .mul },
        .{ "div", .div },
        .{ "mod", .mod },
        .{ "lt", .lt },
        .{ "gt", .gt },
        .{ "le", .le },
        .{ "ge", .ge },
        .{ "eq", .eq },
        .{ "ne", .ne },
        .{ "and", .@"and" },
        .{ "or", .@"or" },
        .{ "neg", .neg },
        .{ "not", .not },
        .{ "jmp", .jmp },
        .{ "jz", .jz },
        .{ "prtc", .prtc },
        .{ "prts", .prts },
        .{ "prti", .prti },
        .{ "halt", .halt },
    });

    pub fn fromString(str: []const u8) Op {
        return from_string.get(str).?;
    }
};

// 100 lines of code to load serialized bytecode, eh
fn loadBytecode(
    allocator: std.mem.Allocator,
    str: []const u8,
    string_pool: *std.ArrayList([]const u8),
    globals: *std.ArrayList(i32),
) !std.ArrayList(u8) {
    var result: std.ArrayList(u8) = .empty;
    var line_it = std.mem.splitScalar(u8, str, '\n');
    while (line_it.next()) |line| {
        if (std.mem.indexOf(u8, line, "halt")) |_| {
            var tok_it = std.mem.tokenizeScalar(u8, line, ' ');
            const size = try std.fmt.parseInt(usize, tok_it.next().?, 10);
            try result.resize(allocator, size + 1);
            break;
        }
    }

    line_it = std.mem.splitScalar(u8, str, '\n');
    const first_line = line_it.next().?;
    const strings_index = std.mem.indexOf(u8, first_line, " Strings: ").?;
    const globals_size = try std.fmt.parseInt(usize, first_line["Datasize: ".len..strings_index], 10);
    const string_pool_size = try std.fmt.parseInt(usize, first_line[strings_index + " Strings: ".len ..], 10);
    try globals.resize(allocator, globals_size);
    try string_pool.ensureTotalCapacity(allocator, string_pool_size);
    var string_cnt: usize = 0;
    while (string_cnt < string_pool_size) : (string_cnt += 1) {
        const line = line_it.next().?;
        var program_string = try std.ArrayList(u8).initCapacity(allocator, line.len);
        var escaped = false;
        // Skip double quotes
        for (line[1 .. line.len - 1]) |ch| {
            if (escaped) {
                escaped = false;
                switch (ch) {
                    '\\' => try program_string.append(allocator, '\\'),
                    'n' => try program_string.append(allocator, '\n'),
                    else => {
                        std.debug.print("unknown escape sequence: {c}\n", .{ch});
                        std.process.exit(1);
                    },
                }
            } else {
                switch (ch) {
                    '\\' => escaped = true,
                    else => try program_string.append(allocator, ch),
                }
            }
        }
        try string_pool.append(allocator, program_string.items);
    }
    while (line_it.next()) |line| {
        if (line.len == 0) break;

        var tok_it = std.mem.tokenizeScalar(u8, line, ' ');
        const address = try std.fmt.parseInt(usize, tok_it.next().?, 10);
        const op = Op.fromString(tok_it.next().?);
        result.items[address] = @intFromEnum(op);
        switch (op) {
            .fetch, .store => {
                const index_bracketed = tok_it.rest();
                const index = try std.fmt.parseInt(i32, index_bracketed[1 .. index_bracketed.len - 1], 10);
                insertInt(&result, address + 1, index);
            },
            .push => {
                insertInt(&result, address + 1, try std.fmt.parseInt(i32, tok_it.rest(), 10));
            },
            .jmp, .jz => {
                _ = tok_it.next();
                insertInt(&result, address + 1, try std.fmt.parseInt(i32, tok_it.rest(), 10));
            },
            else => {},
        }
    }
    return result;
}

fn insertInt(array: *std.ArrayList(u8), address: usize, n: i32) void {
    std.mem.writeInt(i32, array.items[address..][0..4], n, .little);
}
