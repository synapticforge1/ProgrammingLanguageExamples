// Rosetta Code: Memory allocation - https://rosettacode.org/wiki/Memory_allocation
// Transliterated from main_c.c (Rosetta Code has no Swift solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Heap through UnsafeMutablePointer (malloc-style); the local array stands in for stack memory.
func sum(_ p: UnsafeMutablePointer<Int32>, _ n: Int) -> Int32 {
    var s: Int32 = 0
    for i in 0..<n { s += p[i] }
    return s
}

var ints = UnsafeMutablePointer<Int32>.allocate(capacity: 10)
for i in 0..<10 { ints[i] = Int32(i * i) }
print("heap: 10 ints filled with i*i, sum = \(sum(ints, 10))")

let bigger = UnsafeMutablePointer<Int32>.allocate(capacity: 11) // grow: allocate, copy, free the old block
bigger.update(from: ints, count: 10)
ints.deallocate()
ints = bigger
ints[10] = 100
print("heap: grown to 11 ints, last = \(ints[10]), sum = \(sum(ints, 11))")

let zeroed = UnsafeMutablePointer<Int32>.allocate(capacity: 10)
zeroed.initialize(repeating: 0, count: 10)
print("heap: zeroed 10 ints, sum = \(sum(zeroed, 10))")

var onstack = [Int32](repeating: 0, count: 10)
for i in 0..<10 { onstack[i] = Int32(i * 3) }
print("stack: 10 ints filled with i*3, sum = \(onstack.reduce(0, +))")

ints.deallocate()
zeroed.deallocate()
print("released")
