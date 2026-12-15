# Rosetta Code: Executable library - https://rosettacode.org/wiki/Executable_library
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Single file (D42): this one file holds both parts of the task, the hailstone library functions with their own demo, and the client that uses them.
# Nu is an interpreter (about 3 us a step), so the 100,000 lengths are computed once with hailstone-length: the library demo returns them and the client counts them.

# ---- the library ----
def hailstone [start: int] {
    mut n = $start
    mut seq = [$n]
    while $n > 1 {
        $n = if ($n mod 2) == 1 { 3 * $n + 1 } else { $n // 2 }
        $seq = ($seq | append $n)
    }
    $seq
}

# the length of hailstone(start), without building the sequence
def hailstone-length [start: int] {
    mut n = $start
    mut len = 1
    while $n > 1 {
        $n = if ($n mod 2) == 1 { 3 * $n + 1 } else { $n // 2 }
        $len += 1
    }
    $len
}

def list [a: list<int>] { "[" + ($a | each { into string } | str join ", ") + "]" }

# The library's own demo; returns the lengths of hailstone(1) .. hailstone(99999).
def library-main [] {
    let h = (hailstone 27)
    let len = ($h | length)
    print $"hailstone\(27\) has ($len) elements, starts with (list ($h | first 4)) and ends with (list ($h | last 4))."
    let lengths = (1..<100000 | each {|i| hailstone-length $i })
    let max_len = ($lengths | math max)
    let max_n = (($lengths | enumerate | where item == $max_len | first).index + 1)
    print $"Maximum length ($max_len) was found for hailstone\(($max_n)\) for numbers <100,000"
    $lengths
}

# ---- the client ----
let lengths = (library-main)

let upto = 100000
let top = ($lengths | uniq --count | sort-by count | last)
print $"The length of hailstone sequence that is most common for\nhailstone\(n\) where 1<=n<($upto), is ($top.value). It occurs ($top.count) times."
