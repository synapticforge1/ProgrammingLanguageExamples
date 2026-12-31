# Rosetta Code: Subleq - https://rosettacode.org/wiki/Subleq
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
def subleq [code: list<int>] {
    mut a = $code
    mut i = 0
    while $i >= 0 {
        if ($a | get $i) == -1 {
            let b = ($a | get ($i + 1))
            $a = ($a | update $b ((input --bytes-until-any "" 1 | into int) | default 0))
        } else if ($a | get ($i + 1)) == -1 {
            print -n (char --integer ($a | get ($a | get $i)))
        } else {
            let b = ($a | get ($i + 1))
            let v = (($a | get $b) - ($a | get ($a | get $i)))
            $a = ($a | update $b $v)
            if $v <= 0 {
                $i = ($a | get ($i + 2))
                continue
            }
        }
        $i += 3
    }
}

# rsc/subleqCode.txt: the number of words, then the words
subleq (open --raw rsc/subleqCode.txt | str trim | split row -r "\\s+" | skip 1 | each { into int })
