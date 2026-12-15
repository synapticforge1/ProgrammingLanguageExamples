# Rosetta Code: Selectively replace multiple instances of a character within a string - https://rosettacode.org/wiki/Selectively_replace_multiple_instances_of_a_character_within_a_string
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
def tr-string [old: string, rep: record] {
    mut seen = {}
    mut out = ""
    for c in ($old | split chars) {
        let i = ($seen | get -o $c | default 0) + 1
        $seen = ($seen | upsert $c $i)
        let r = ($rep | get -o $c | default {} | get -o ($i | into string) | default $c)
        $out = $out + $r
    }
    $out
}

let rep = {
    a: {"1": "A", "2": "B", "4": "C", "5": "D"}
    b: {"1": "E"}
    r: {"2": "F"}
}
print $"abracadabra -> (tr-string 'abracadabra' $rep)"
