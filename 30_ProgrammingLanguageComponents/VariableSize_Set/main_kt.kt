// Rosetta Code: Variable size/Set - https://rosettacode.org/wiki/Variable_size/Set
// Based on the Rosetta Code Kotlin solution (GFDL 1.3), with the shared variable list added. See ATTRIBUTION.md.
// Kotlin has no complex type: its size is that of the two floating point parts.
fun main() {
   /* ranges for variables of the primitive numeric types */
   println("A  Byte   variable has a range of :  ${Byte.MIN_VALUE} to ${Byte.MAX_VALUE}")
   println("A  Short  variable has a range of :  ${Short.MIN_VALUE} to ${Short.MAX_VALUE}")
   println("An Int    variable has a range of :  ${Int.MIN_VALUE} to ${Int.MAX_VALUE}")
   println("A  Long   variable has a range of :  ${Long.MIN_VALUE} to ${Long.MAX_VALUE}")
   println("A  Float  variable has a range of :  ${Float.MIN_VALUE} to ${Float.MAX_VALUE}")
   println("A  Double variable has a range of :  ${Double.MIN_VALUE} to ${Double.MAX_VALUE}")
   println()
   println("i: ${Int.SIZE_BYTES} bytes")
   println("r: ${Char.SIZE_BYTES} bytes")
   println("f: ${Double.SIZE_BYTES} bytes")
   println("c: ${2 * Double.SIZE_BYTES} bytes")
   println("iMin: ${Byte.SIZE_BYTES} bytes")
   println("rMin: ${UByte.SIZE_BYTES} bytes")
   println("fMin: ${Float.SIZE_BYTES} bytes")
   println("cMin: ${2 * Float.SIZE_BYTES} bytes")
}
