# Rosetta Code: Compiler/virtual machine interpreter - https://rosettacode.org/wiki/Compiler/virtual_machine_interpreter
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# Changed (D99): a backslash before any character but n or another backslash is kept (the program hung on it).
# Note: division and modulo truncate toward zero (C semantics) with integer arithmetic instead of Python's float round trip.
from std.sys import argv

comptime op_fetch = 0
comptime op_store = 1
comptime op_push = 2
comptime op_add = 3
comptime op_sub = 4
comptime op_mul = 5
comptime op_div = 6
comptime op_mod = 7
comptime op_lt = 8
comptime op_gt = 9
comptime op_le = 10
comptime op_ge = 11
comptime op_eq = 12
comptime op_ne = 13
comptime op_and = 14
comptime op_or = 15
comptime op_neg = 16
comptime op_not = 17
comptime op_jmp = 18
comptime op_jz = 19
comptime op_prtc = 20
comptime op_prts = 21
comptime op_prti = 22
comptime op_halt = 23
comptime word_size = 4


def code_map() -> Dict[String, Int]:
    return {
        "fetch": op_fetch, "store": op_store, "push": op_push, "add": op_add,
        "sub": op_sub, "mul": op_mul, "div": op_div, "mod": op_mod,
        "lt": op_lt, "gt": op_gt, "le": op_le, "ge": op_ge,
        "eq": op_eq, "ne": op_ne, "and": op_and, "or": op_or,
        "not": op_not, "neg": op_neg, "jmp": op_jmp, "jz": op_jz,
        "prtc": op_prtc, "prts": op_prts, "prti": op_prti, "halt": op_halt,
    }


def emit_word(mut code: List[Int], x: Int):
    # little-endian 32-bit word, one byte at a time
    var u = x & 0xFFFFFFFF
    for _ in range(word_size):
        code.append(u & 0xFF)
        u >>= 8


def read_word(code: List[Int], pc: Int) -> Int:
    var u = 0
    for i in range(word_size):
        u |= code[pc + i] << (8 * i)
    if u >= 0x80000000:
        u -= 0x100000000
    return u


def b2i(b: Bool) -> Int:
    return 1 if b else 0


def str_trans(srce: String) -> String:
    var dest = String()
    var bs = srce.as_bytes()
    var n = len(bs)
    var i = 0
    while i < n:
        if bs[i] == 92 and i + 1 < n:  # backslash
            if bs[i + 1] == 110:  # n
                dest += "\n"
                i += 2
            elif bs[i + 1] == 92:
                dest += "\\"
                i += 2
            else:
                dest += "\\"
                i += 1
        else:
            dest += chr(Int(bs[i]))
            i += 1
    return dest


def strip_quotes(s: String) -> String:
    var bs = s.as_bytes()
    var a = 0
    var b = len(bs)
    while a < b and (bs[a] == 34 or bs[a] == 13):
        a += 1
    while b > a and (bs[b - 1] == 34 or bs[b - 1] == 13):
        b -= 1
    var r = String(s[byte=a:b])
    return r^


def run_vm(data_size: Int, code: List[Int], string_pool: List[String]):
    var stack = List[Int](length=data_size + 1, fill=0)
    var pc = 0
    var out = String()
    while True:
        var op = code[pc]
        pc += 1
        var n = len(stack)
        if op == op_fetch:
            stack.append(stack[read_word(code, pc)])
            pc += word_size
        elif op == op_store:
            var v = stack.pop()
            stack[read_word(code, pc)] = v
            pc += word_size
        elif op == op_push:
            stack.append(read_word(code, pc))
            pc += word_size
        elif op == op_add:
            stack[n - 2] += stack[n - 1]
            _ = stack.pop()
        elif op == op_sub:
            stack[n - 2] -= stack[n - 1]
            _ = stack.pop()
        elif op == op_mul:
            stack[n - 2] *= stack[n - 1]
            _ = stack.pop()
        elif op == op_div:
            var a = stack[n - 2]
            var b = stack[n - 1]
            var q = abs(a) // abs(b)
            stack[n - 2] = q if (a < 0) == (b < 0) else -q
            _ = stack.pop()
        elif op == op_mod:
            var a = stack[n - 2]
            var b = stack[n - 1]
            var r = abs(a) % abs(b)
            stack[n - 2] = -r if a < 0 else r
            _ = stack.pop()
        elif op == op_lt:
            stack[n - 2] = b2i(stack[n - 2] < stack[n - 1])
            _ = stack.pop()
        elif op == op_gt:
            stack[n - 2] = b2i(stack[n - 2] > stack[n - 1])
            _ = stack.pop()
        elif op == op_le:
            stack[n - 2] = b2i(stack[n - 2] <= stack[n - 1])
            _ = stack.pop()
        elif op == op_ge:
            stack[n - 2] = b2i(stack[n - 2] >= stack[n - 1])
            _ = stack.pop()
        elif op == op_eq:
            stack[n - 2] = b2i(stack[n - 2] == stack[n - 1])
            _ = stack.pop()
        elif op == op_ne:
            stack[n - 2] = b2i(stack[n - 2] != stack[n - 1])
            _ = stack.pop()
        elif op == op_and:
            stack[n - 2] = b2i(stack[n - 2] != 0 and stack[n - 1] != 0)
            _ = stack.pop()
        elif op == op_or:
            stack[n - 2] = b2i(stack[n - 2] != 0 or stack[n - 1] != 0)
            _ = stack.pop()
        elif op == op_neg:
            stack[n - 1] = -stack[n - 1]
        elif op == op_not:
            stack[n - 1] = b2i(stack[n - 1] == 0)
        elif op == op_jmp:
            pc += read_word(code, pc)
        elif op == op_jz:
            if stack.pop() != 0:
                pc += word_size
            else:
                pc += read_word(code, pc)
        elif op == op_prtc:
            out += chr(stack.pop())
        elif op == op_prts:
            out += string_pool[stack.pop()]
        elif op == op_prti:
            out += String(stack.pop())
        elif op == op_halt:
            break
    print(out, end="")


def main() raises:
    var name = "rsc/input.txt"
    var args = argv()
    if len(args) > 1:
        name = String(args[1])
    var text: String
    try:
        with open(name, "r") as f:
            text = f.read()
    except:
        print("Can't open", name)
        return
    var lines = text.split("\n")
    var codes = code_map()
    var code = List[Int]()
    var string_pool = List[String]()

    if len(lines) == 0 or len(String(lines[0]).split()) < 4:
        print("empty line")
        return
    var head = String(lines[0]).split()
    var data_size = atol(head[1])
    var n_strings = atol(head[3])
    for i in range(n_strings):
        string_pool.append(str_trans(strip_quotes(String(lines[1 + i]))))

    for li in range(1 + n_strings, len(lines)):
        var parts = String(lines[li]).split()
        if len(parts) < 2:
            continue
        var offset = atol(parts[0])
        var instr = String(parts[1])
        if instr not in codes:
            print("Unknown instruction", instr, "at", offset)
            return
        var opcode = codes[instr]
        code.append(opcode)
        if opcode == op_jmp or opcode == op_jz:
            var p = atol(parts[3])
            emit_word(code, p - (offset + 1))
        elif opcode == op_push:
            emit_word(code, atol(parts[2]))
        elif opcode == op_fetch or opcode == op_store:
            var s = String(parts[2])
            var inner = String(s[byte=1 : s.byte_length() - 1])
            emit_word(code, atol(inner))

    run_vm(data_size, code, string_pool)
