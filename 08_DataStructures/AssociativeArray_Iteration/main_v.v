// Rosetta Code: Associative array/Iteration - https://rosettacode.org/wiki/Associative_array/Iteration
// Based on the Rosetta Code V (Vlang) solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
fn main() {
    my_map := {
        "hello": 13,
        "world": 31,
        "!"    : 71 }

    // iterating over key-value pairs:
    for key, value in my_map {
        println("key = ${key}, value = ${value}")
    }

    // iterating over keys:
    for key, _ in my_map {
        println("key = ${key}")
    }
    for key in my_map.keys() {
        println("key = ${key}")
    }

    // iterating over values:
    for _, value in my_map {
        println("value = ${value}")
    }
}
