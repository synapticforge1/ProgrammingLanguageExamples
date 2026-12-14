# Rosetta Code: Arrays - https://rosettacode.org/wiki/Arrays
# Transliterated from main_py.py (Rosetta Code has no Julia solution for this task). Task text: GFDL 1.3. See ATTRIBUTION.md.
array = Int[]
push!(array, 1)
push!(array, 3)
array[1] = 2   # Julia arrays are 1-based: this is the first element
println(array[1])
