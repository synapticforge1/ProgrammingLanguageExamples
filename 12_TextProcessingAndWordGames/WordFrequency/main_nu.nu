# Rosetta Code: Word frequency - https://rosettacode.org/wiki/Word_frequency
# Adapted from the Rosetta Code Nu solution (GFDL 1.3), counting every word with `uniq --count` instead of a stop-word histogram. See ATTRIBUTION.md.
def row [word: string, count: any] {
    print $"(($word | fill --alignment right --width 10)) (($count | into string | fill --alignment right --width 6))"
}

def lesm [] {
    # words: letters, digits and underscore (Unicode-aware, like Python's \w)
    let words = (open --raw rsc/les_mis_135-0.txt | str lowercase | parse --regex '(?<w>[\p{L}\p{N}_]+)' | get w)
    # `uniq` lists words in first-seen order, which breaks ties between equal counts
    let first = ($words | uniq | enumerate | each {|r| { value: $r.item, idx: $r.index } })
    $words
    | uniq --count
    | join $first value
    | insert neg {|r| 0 - $r.count }
    | sort-by neg idx
}

row "WORD" "COUNT"
for r in (lesm | first 10) {
    row $r.value $r.count
}
