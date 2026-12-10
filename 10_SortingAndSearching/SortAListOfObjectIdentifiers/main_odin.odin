// Rosetta Code: Sort a list of object identifiers - https://rosettacode.org/wiki/Sort_a_list_of_object_identifiers
// Transliterated from main_go.go (Rosetta Code has no Odin solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
package main

import "core:fmt"
import "core:strconv"
import "core:strings"

test_cases := [?]string{
    "1.3.6.1.4.1.11.2.17.19.3.4.0.10",
    "1.3.6.1.4.1.11.2.17.5.2.0.79",
    "1.3.6.1.4.1.11.2.17.19.3.4.0.4",
    "1.3.6.1.4.1.11150.3.4.0.1",
    "1.3.6.1.4.1.11.2.17.19.3.4.0.1",
    "1.3.6.1.4.1.11150.3.4.0",
}

// a parsed representation
Oid :: struct {
    text:  string,
    parts: [dynamic]u64,
}

// "constructor" parses string representation
new_oid :: proc(s: string) -> Oid {
    o := Oid{text = s}
    fields := strings.split(s, ".")
    defer delete(fields)
    for f in fields {
        n, _ := strconv.parse_u64(f)
        append(&o.parts, n)
    }
    return o
}

// lexicographic definition: less if prefix or if element is <
less :: proc(a, b: Oid) -> bool {
    for v, x in b.parts {
        if x == len(a.parts) || a.parts[x] < v {
            return true
        }
        if a.parts[x] > v {
            break
        }
    }
    return false
}

main :: proc() {
    oids: [len(test_cases)]Oid
    for s, i in test_cases {
        oids[i] = new_oid(s)
    }
    // insertion sort
    for i in 1 ..< len(oids) {
        key := oids[i]
        j := i - 1
        for j >= 0 && less(key, oids[j]) {
            oids[j + 1] = oids[j]
            j -= 1
        }
        oids[j + 1] = key
    }
    for o in oids {
        fmt.println(o.text)
    }
}
