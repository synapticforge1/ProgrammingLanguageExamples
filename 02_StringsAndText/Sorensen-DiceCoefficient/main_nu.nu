# Rosetta Code: Sørensen–Dice coefficient - https://rosettacode.org/wiki/Sorensen%E2%80%93Dice_coefficient
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.

# convert a phrase into a count of bigram tokens of its words: a table of {value, count}
def tokenizetext [txt: string] {
    $txt | str downcase | split row ' ' | each {|wrd|
        let c = ($wrd | split chars)
        let n = ($c | length)
        if $n == 1 {
            [$wrd]
        } else if $n < 2 {
            []
        } else {
            0..<($n - 1) | each {|i| $c | slice $i..($i + 1) | str join }
        }
    } | flatten | uniq --count
}

# Sorenson-Dice similarity of multisets
def sorenson_dice [bc1: table, bc2: table] {
    let n1 = ($bc1 | get count | math sum)
    let n2 = ($bc2 | get count | math sum)
    mut inter = 0
    for t in $bc1 {
        let m = ($bc2 | where value == $t.value)
        if ($m | is-not-empty) {
            $inter += ([$t.count ($m | first | get count)] | math min)
        }
    }
    2 * $inter / ($n1 + $n2)
}

let alltasks = (open --raw rsc/tasklist_sorenson.txt | split row "\n")
let taskbigrams = ($alltasks | each {|t| tokenizetext $t })

for testtext in ["Primordial primes" "Sunkist-Giuliani formula" "Sieve of Euripides" "Chowder numbers"] {
    let bt = (tokenizetext $testtext)
    let taskvalues = (0..<($alltasks | length) | each {|i|
        {val: (sorenson_dice $bt ($taskbigrams | get $i)), task: ($alltasks | get $i)}
    })
    print $"\n($testtext):"
    # value descending, ties by task text descending
    for r in ($taskvalues | sort-by val task --reverse | first 5) {
        print $"  ($r.val | into string --decimals 6)  ($r.task)"
    }
}
