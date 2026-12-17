// Rosetta Code: Variable size/Set - https://rosettacode.org/wiki/Variable_size/Set
// Transliterated from main_go.go (Rosetta Code has no Swift solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Swift has no complex type in its standard library: a struct of two floats stands in for it.
struct Complex { var re: Double; var im: Double }
struct ComplexF { var re: Float; var im: Float }

let i = 5 // default type is Int
let r: Character = "5"
let f = 5.0 // default type is Double
let c = Complex(re: 0, im: 5)
print("i: \(MemoryLayout.size(ofValue: i)) bytes")
print("r: \(MemoryLayout.size(ofValue: r)) bytes")
print("f: \(MemoryLayout.size(ofValue: f)) bytes")
print("c: \(MemoryLayout.size(ofValue: c)) bytes")
let iMin = Int8(5)
let rMin = UInt8(ascii: "5")
let fMin = Float(5.0)
let cMin = ComplexF(re: 0, im: 5)
print("iMin: \(MemoryLayout.size(ofValue: iMin)) bytes")
print("rMin: \(MemoryLayout.size(ofValue: rMin)) bytes")
print("fMin: \(MemoryLayout.size(ofValue: fMin)) bytes")
print("cMin: \(MemoryLayout.size(ofValue: cMin)) bytes")
