# Original benchmark from this collection (not a Rosetta Code task): Calc_N
# Transliterated from main_py.py.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# Mojo 1.2 has no public parallelize, so the numba prange over the outer a1 loop becomes native POSIX threads
# (pthread_create/pthread_join through external_call, owner decision D80): one thread per logical core, a1 values
# split in strides, each thread writing its sum to its own result slot.
from std.ffi import external_call
from std.memory import alloc, dealloc, Layout
from std.sys import num_logical_cores, stderr
from std.time import perf_counter_ns


def partial(n: Int, a1: Int) -> Int:
    var acc = 0
    var r1 = n - a1
    for a2 in range(a1, r1 // 7 + 1):
        var r2 = r1 - a2
        var x2 = a1 ^ a2
        for a3 in range(a2, r2 // 6 + 1):
            var r3 = r2 - a3
            var x3 = x2 ^ a3
            for a4 in range(a3, r3 // 5 + 1):
                var r4 = r3 - a4
                var x4 = x3 ^ a4
                for a5 in range(a4, r4 // 4 + 1):
                    var r5 = r4 - a5
                    var x5 = x4 ^ a5
                    for a6 in range(a5, r5 // 3 + 1):
                        var r6 = r5 - a6
                        var x6 = x5 ^ a6
                        for a7 in range(a6, r6 // 2 + 1):
                            acc += x6 ^ a7 ^ (r6 - a7)
    return acc


def worker(arg: Int) abi("C") -> Int:
    # job slot: [n, first a1, stride, max_a1, result]
    var job = Pointer[Int, MutAnyOrigin](unsafe_from_address=arg)
    var n = job[unsafe_offset=0]
    var sum = 0
    var a1 = job[unsafe_offset=1]
    while a1 <= job[unsafe_offset=3]:
        sum += partial(n, a1)
        a1 += job[unsafe_offset=2]
    job[unsafe_offset=4] = sum
    return 0


def calc_n(n: Int) raises:
    var t1 = perf_counter_ns()
    var nt = num_logical_cores()
    var jobs = alloc(Layout[Int](count=nt * 5))
    var tids = alloc(Layout[UInt64](count=nt))
    var jp = jobs.unsafe_ptr()
    var tp = tids.unsafe_ptr()
    for i in range(nt):
        jp[unsafe_offset=i * 5] = n
        jp[unsafe_offset=i * 5 + 1] = i + 1
        jp[unsafe_offset=i * 5 + 2] = nt
        jp[unsafe_offset=i * 5 + 3] = n // 8
        jp[unsafe_offset=i * 5 + 4] = 0
        _ = external_call["pthread_create", Int32](Int(tp) + i * 8, 0, worker, Int(jp) + i * 40)
    var total = 0
    for i in range(nt):
        _ = external_call["pthread_join", Int32](tp[unsafe_offset=i], 0)
        total += jp[unsafe_offset=i * 5 + 4]
    dealloc(jobs^)
    dealloc(tids^)
    print(t"n = {n}, ans = {total}")
    var cost = Float64(Int(perf_counter_ns() - t1)) / 1e9
    print(t"n = {n}, cost = {cost}s", file=stderr)


def main() raises:
    for n in [100, 160, 300, 400, 500, 600]:
        calc_n(n)
