// Rosetta Code: Associative array/Iteration - https://rosettacode.org/wiki/Associative_array/Iteration
// Transliterated from main_ts.ts (Rosetta Code has no AssemblyScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Map<K, V> iterates in insertion order.
const myDict = new Map<string, i32>();
myDict.set("hello", 13);
myDict.set("world", 31);
myDict.set("!", 71);

const keys = myDict.keys();
const values = myDict.values();

// iterating over key-value pairs:
for (let i = 0; i < keys.length; i++) {
  console.log("key = " + keys[i] + ", value = " + myDict.get(keys[i]).toString());
}

// iterating over keys:
for (let i = 0; i < keys.length; i++) {
  console.log("key = " + keys[i]);
}
for (let i = 0; i < keys.length; i++) {
  console.log("key = " + keys[i]);
}

// iterating over values:
for (let i = 0; i < values.length; i++) {
  console.log("value = " + values[i].toString());
}
