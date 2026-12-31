// Rosetta Code: Two's complement - https://rosettacode.org/wiki/Two's_complement
// Transliterated from main_py.py (Rosetta Code has no Swift solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
func bits(_ x: UInt32) -> String {
    let s = String(x, radix: 2)
    return String(repeating: "0", count: 32 - s.count) + s
}

let values: [Int32] = [0, 1, -1, 42, -42, 2147483647, Int32.min]
for n in values {
    let b = UInt32(bitPattern: n)
    let plusOne = ~b &+ 1
    print("n=\(n) bits=\(bits(b)) flipped=\(bits(~b)) plus_one=\(bits(plusOne)) result=\(Int32(bitPattern: plusOne))")
}
