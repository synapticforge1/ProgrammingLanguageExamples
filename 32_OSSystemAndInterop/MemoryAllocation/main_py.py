# Rosetta Code: Memory allocation - https://rosettacode.org/wiki/Memory_allocation
# Based on the Rosetta Code Python solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
# Python is garbage collected: array allocates, and del drops the reference (the memory is then reclaimed).
from array import array

ints = array('l', [i * i for i in range(10)])
print(f"heap: 10 ints filled with i*i, sum = {sum(ints)}")

ints.append(100)  # the buffer grows
print(f"heap: grown to {len(ints)} ints, last = {ints[10]}, sum = {sum(ints)}")

zeroed = array('l', bytes(10 * array('l').itemsize))
print(f"heap: zeroed 10 ints, sum = {sum(zeroed)}")

# Python has no stack arrays; a tuple of ints stands in for a fixed-size local block
fixed = tuple(i * 3 for i in range(10))
print(f"stack: 10 ints filled with i*3, sum = {sum(fixed)}")

del ints, zeroed
print("released")
