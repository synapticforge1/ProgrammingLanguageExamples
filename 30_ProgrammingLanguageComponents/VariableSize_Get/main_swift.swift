// Rosetta Code: Variable size/Get - https://rosettacode.org/wiki/Variable_size/Get
// Based on the Rosetta Code Swift solution (GFDL 1.3), updated for MemoryLayout (sizeof and sizeofValue are gone). See ATTRIBUTION.md.
// sizeof and sizeofValue return the size in bytes.
print(MemoryLayout<Int>.size)
var i: Int = 42
print(MemoryLayout.size(ofValue: i))
// The size returned is that of the top level value and does not
// include any referenced data.  A type like String always returns
// the same number, the size of the String struct.
print(MemoryLayout.size(ofValue: "Rosetta"))
print(MemoryLayout.size(ofValue: "Code"))
i += 1
