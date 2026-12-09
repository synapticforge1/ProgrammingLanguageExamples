# Rosetta Code: Stream merge - https://rosettacode.org/wiki/Stream_merge
# Transliterated from main_c.c (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# N-stream merge: keep one buffered item per stream, write the smallest, refill from its stream.
mut streams = [
    ["ant" "cat" "emu" "hen"]
    ["bee" "cat" "dog" "hen" "owl"]
    ["ape" "bat" "dog" "fox" "yak"]
]

loop {
    # (head, stream index) of every non-exhausted stream; sort-by is stable so ties go to the first stream
    let heads = ($streams | enumerate | where {|s| ($s.item | length) > 0 } | each {|s| {head: ($s.item | first), idx: $s.index} })
    if ($heads | is-empty) { break }
    let best = ($heads | sort-by head | first)
    print $best.head
    $streams = ($streams | update $best.idx {|s| $s | skip 1 })
}
