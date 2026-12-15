// Rosetta Code: Memory allocation - https://rosettacode.org/wiki/Memory_allocation
// Based on the Rosetta Code Kotlin solution (GFDL 1.3), with a main added for the shared test data. See ATTRIBUTION.md.
// Garbage collected: allocation is new/array creation, and releasing is dropping the last reference (the collector reclaims it later).
fun main() {
    var ints: IntArray? = IntArray(10) { it * it } // new array allocated on the heap
    println("heap: 10 ints filled with i*i, sum = ${ints!!.sum()}")

    ints = ints.copyOf(11) // a new, larger array; the old one becomes garbage
    ints[10] = 100
    println("heap: grown to ${ints.size} ints, last = ${ints[10]}, sum = ${ints.sum()}")

    var zeroed: IntArray? = IntArray(10) // zero-filled
    println("heap: zeroed 10 ints, sum = ${zeroed!!.sum()}")

    var sum = 0 // locals live in the stack frame
    for (i in 0 until 10) sum += i * 3
    println("stack: 10 ints filled with i*3, sum = $sum")

    ints = null // nullable, so the reference can be dropped, as in the RC solution
    zeroed = null
    println("released")
}
