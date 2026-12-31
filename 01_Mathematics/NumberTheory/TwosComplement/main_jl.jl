# Rosetta Code: Two's complement - https://rosettacode.org/wiki/Two's_complement
# Transliterated from main_py.py (Rosetta Code has no Julia solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
bits(x::UInt32) = string(x, base=2, pad=32)

for n in Int32[0, 1, -1, 42, -42, 2147483647, typemin(Int32)]
    b = reinterpret(UInt32, n)
    plus_one = ~b + one(UInt32)
    println("n=$n bits=$(bits(b)) flipped=$(bits(~b)) plus_one=$(bits(plus_one)) result=$(reinterpret(Int32, plus_one))")
end
