# Rosetta Code: Combinations - https://rosettacode.org/wiki/Combinations
# Transliterated from main_c.c (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
def comb [pool: int, need: int, chosen: list<int>, at: int] {
    if $pool < ($need + $at) { return }
    if $need == 0 {
        print ($chosen | str join " ")
        return
    }
    # choose the current item, then try without it
    comb $pool ($need - 1) ($chosen | append $at) ($at + 1)
    comb $pool $need $chosen ($at + 1)
}

comb 5 3 [] 0
