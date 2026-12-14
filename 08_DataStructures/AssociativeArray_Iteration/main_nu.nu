# Rosetta Code: Associative array/Iteration - https://rosettacode.org/wiki/Associative_array/Iteration
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# A record keeps its fields in insertion order.
let my_dict = {hello: 13, world: 31, "!": 71}

# iterating over key-value pairs:
for pair in ($my_dict | transpose key value) {
    print $"key = ($pair.key), value = ($pair.value)"
}

# iterating over keys:
for key in ($my_dict | columns) {
    print $"key = ($key)"
}
for key in ($my_dict | columns) {
    print $"key = ($key)"
}

# iterating over values:
for value in ($my_dict | values) {
    print $"value = ($value)"
}
