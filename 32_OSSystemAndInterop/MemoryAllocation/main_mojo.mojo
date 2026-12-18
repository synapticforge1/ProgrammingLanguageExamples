# Rosetta Code: Memory allocation - https://rosettacode.org/wiki/Memory_allocation
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# Heap memory is an Allocation from alloc(Layout), freed by hand with dealloc; the stack block is an Array.
from std.memory import alloc, dealloc, Layout


def main():
    var n = 10
    var ints_mem = alloc(Layout[Int](count=n))
    var ints = ints_mem.unsafe_ptr()
    for i in range(n):
        ints[unsafe_offset=i] = i * i
    var s = 0
    for i in range(n):
        s += ints[unsafe_offset=i]
    print(t"heap: 10 ints filled with i*i, sum = {s}")

    # the buffer grows: allocate a bigger block, copy, free the old one
    var bigger_mem = alloc(Layout[Int](count=n + 1))
    var bigger = bigger_mem.unsafe_ptr()
    for i in range(n):
        bigger[unsafe_offset=i] = ints[unsafe_offset=i]
    dealloc(ints_mem^)
    bigger[unsafe_offset=n] = 100
    s = 0
    for i in range(n + 1):
        s += bigger[unsafe_offset=i]
    print(t"heap: grown to {n + 1} ints, last = {bigger[unsafe_offset=n]}, sum = {s}")

    var zeroed_mem = alloc(Layout[Int](count=n))
    var zeroed = zeroed_mem.unsafe_ptr()
    for i in range(n):
        zeroed[unsafe_offset=i] = 0
    s = 0
    for i in range(n):
        s += zeroed[unsafe_offset=i]
    print(t"heap: zeroed 10 ints, sum = {s}")

    var fixed = Array[Int, 10](fill=0)
    for i in range(10):
        fixed[i] = i * 3
    s = 0
    for i in range(10):
        s += fixed[i]
    print(t"stack: 10 ints filled with i*3, sum = {s}")

    dealloc(bigger_mem^)
    dealloc(zeroed_mem^)
    print("released")
