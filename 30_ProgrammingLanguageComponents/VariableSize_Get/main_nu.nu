# Rosetta Code: Variable size/Get - https://rosettacode.org/wiki/Variable_size/Get
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Nu has no sizeof: the closest honest means is `into binary`, which gives a value's bytes, and `bytes length`.
print $"int: (42 | into binary | bytes length) bytes"
print $"float: (3.14 | into binary | bytes length) bytes"
print $"string 'hello world': ('hello world' | into binary | bytes length) bytes"
print $"string 'hello ♁': ('hello ♁' | into binary | bytes length) bytes"
