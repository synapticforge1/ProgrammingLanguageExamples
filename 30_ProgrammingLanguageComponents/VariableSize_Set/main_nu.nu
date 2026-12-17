# Rosetta Code: Variable size/Set - https://rosettacode.org/wiki/Variable_size/Set
# Transliterated from main_go.go (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Nu has no way to choose a variable's size (D73): an int is 64 bits and a float is a double. The program shows the
# byte length of each value converted to binary, and builds the smaller sizes as binary literals of the wanted length.
print $"i: (5 | into binary | bytes length) bytes"
print $"r: ('5' | into binary | bytes length) bytes"
print $"f: (5.0 | into binary | bytes length) bytes"
print $"c: ((0.0 | into binary) ++ (5.0 | into binary) | bytes length) bytes"
print $"iMin: (0x[05] | bytes length) bytes"
print $"rMin: (0x[35] | bytes length) bytes"
print $"fMin: (0x[00 00 a0 40] | bytes length) bytes"
print $"cMin: (0x[00 00 00 00 00 00 a0 40] | bytes length) bytes"
