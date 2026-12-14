# Rosetta Code: Huffman coding - https://rosettacode.org/wiki/Huffman_coding
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Queue ties break on the lowest symbol (as in the Python version), so every language prints the same table.

# Huffman encode a list of {value, count}; returns a list of {sym, code}
def encode [symb2freq: list] {
    # each queue item holds a weight, its first symbol (the tie-break) and its symbols with their codes so far
    mut heap = ($symb2freq | each {|r| {wt: $r.count, key: $r.value, syms: [{sym: $r.value, code: ""}]}})
    while ($heap | length) > 1 {
        let sorted = ($heap | sort-by wt key)
        let lo = ($sorted | get 0)
        let hi = ($sorted | get 1)
        let lo_syms = ($lo.syms | each {|p| {sym: $p.sym, code: $"0($p.code)"}})
        let hi_syms = ($hi.syms | each {|p| {sym: $p.sym, code: $"1($p.code)"}})
        $heap = ($sorted | skip 2 | append {wt: ($lo.wt + $hi.wt), key: $lo.key, syms: ($lo_syms | append $hi_syms)})
    }
    $heap | get 0.syms | each {|p| {sym: $p.sym, code: $p.code, len: ($p.code | str length)}} | sort-by len sym
}

let txt = "this is an example for huffman encoding"
let freqs = ($txt | split chars | uniq --count)
print "Symbol\tWeight\tHuffman Code"
for p in (encode $freqs) {
    let wt = ($freqs | where value == $p.sym | get 0.count)
    print $"($p.sym)\t\t($wt)\t\t($p.code)"
}
