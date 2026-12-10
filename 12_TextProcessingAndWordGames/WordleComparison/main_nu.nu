# Rosetta Code: Wordle comparison - https://rosettacode.org/wiki/Wordle_comparison
# Transliterated from main_c.c (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# 2 = right letter and place, 1 = elsewhere in the answer, 0 = not in the answer
def wordle [answer: string, guess: string] {
    mut a = ($answer | split chars)
    let g = ($guess | split chars)
    mut result = ($g | each { 0 })
    for i in 0..<($g | length) {
        if ($g | get $i) == ($a | get $i) {
            $a = ($a | update $i "")
            $result = ($result | update $i 2)
        }
    }
    for i in 0..<($g | length) {
        if ($result | get $i) == 2 { continue }
        let c = ($g | get $i)
        let ix = ($a | enumerate | where item == $c | get index | get 0?)
        if $ix != null {
            $a = ($a | update $ix "")
            $result = ($result | update $i 1)
        }
    }
    $result
}

def wordle-report [target: string, guess: string] {
    let names = ["gray" "amber" "green"]
    if ($target | split chars | length) != 5 { return $"($target): Expected 5 character target." }
    if ($guess | split chars | length) != 5 { return $"($guess): Expected 5 character guess." }
    let scores = (wordle $target $guess)
    let nums = ($scores | each { into string } | str join ", ")
    let words = ($scores | each { |s| $names | get $s } | str join " ")
    $"($target) -> ($guess) -> [($nums)] -> ($words)"
}

let pairs = [
    [ALLOW LOLLY] [CHANT LATTE] [ROBIN ALERT] [ROBIN SONIC] [ROBIN ROBIN]
    [BULLY LOLLY] [ADAPT SÅLÅD] [Ukraine Ukraíne] [BBAAB BBBBBAA] [BBAABBB AABBBAA]
]
print "Target -> Guess -> Scores\n"
for p in $pairs {
    print (wordle-report ($p | get 0) ($p | get 1))
}
