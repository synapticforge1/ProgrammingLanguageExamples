// Rosetta Code: Associative array/Iteration - https://rosettacode.org/wiki/Associative_array/Iteration
// Based on the Rosetta Code Swift solution (GFDL 1.3), adapted to the shared test data (KeyValuePairs keeps the literal order; a Dictionary would not). See ATTRIBUTION.md.
let myMap: KeyValuePairs<String, Int> = [
	   "hello": 13,
	   "world": 31,
	   "!"    : 71 ]

// iterating over key-value pairs:
for (key, value) in myMap {
	print("key = \(key), value = \(value)")
}
// Just the keys
for (key, _) in myMap
{
	print("key = \(key)")
}
for key in myMap.map({ $0.key })
{
	print("key = \(key)")
}
// Just the values
for value in myMap.map({ $0.value })
{
	print("value = \(value)")
}
