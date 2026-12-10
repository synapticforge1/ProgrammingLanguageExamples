# Rosetta Code: Wordiff - https://rosettacode.org/wiki/Wordiff
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.

# Interactive game, run with a fixed script so the output is the same every time: the players'
# line and the moves come from $scripted_input instead of the keyboard, and the start word is fixed.
let start_word = "boat"
let scripted_input = ["alice bob" "coat" "cat" "cart" "dart" "dirt" "dirty" "dusty"]

def capitalize [s: string] {
    ($s | str substring 0..<1 | str uppercase) + ($s | str substring 1.. | str lowercase)
}

# the word with the letter at index i removed
def without-at [s: string, i: int] {
    $s | split chars | drop nth $i | str join
}

def is-wordiff [wordiffs: list<string>, word: string, dic: list<string>, comment: bool] {
    if not ($word in $dic) {
        if $comment { print "That word is not in my dictionary" }
        return false
    }
    if ($word in $wordiffs) {
        if $comment { print "That word was already used." }
        return false
    }
    let prev = ($wordiffs | last)
    let wl = ($word | str length)
    let pl = ($prev | str length)
    if $wl < $pl {
        let ok = (seq 0 ($pl - 1) | any {|i| (without-at $prev $i) == $word })
        if (not $ok) and $comment { print "Word is not derived by removal of one letter." }
        $ok
    } else if $wl > $pl {
        let wc = ($word | split chars)
        let pc = ($prev | split chars)
        let extra = ($wc | uniq | each {|l|
            let d = (($wc | where $it == $l | length) - ($pc | where $it == $l | length))
            if $d > 0 { $d } else { 0 }
        } | math sum)
        if $extra != 1 {
            if $comment { print "More than one character insertion difference." }
            return false
        }
        let ok = (seq 0 ($wl - 1) | any {|i| (without-at $word $i) == $prev })
        if (not $ok) and $comment { print "Word is not derived by insertion of one letter." }
        $ok
    } else {
        let diffcount = ($word | split chars | zip ($prev | split chars) | where {|p| $p.0 != $p.1 } | length)
        if $diffcount != 1 {
            if $comment { print "More or less than exactly one character changed." }
            return false
        }
        true
    }
}

# Valid alternative words, in alphabetical order, at most `limit` of them. Scanning the whole dictionary
# with a closure per word is too slow in Nu, so this builds every word one change, deletion or insertion away
# from the last word and keeps those in the dictionary; the result is the same set the scan would find.
def could-have-got [wordiffs: list<string>, dic: list<string>, limit: int] {
    let prev = ($wordiffs | last)
    let n = ($prev | str length)
    let letters = ("abcdefghijklmnopqrstuvwxyz" | split chars)
    let removed = (seq 0 ($n - 1) | each {|i| without-at $prev $i })
    let changed = (seq 0 ($n - 1) | each {|i|
        let head = ($prev | str substring 0..<$i)
        let tail = ($prev | str substring ($i + 1)..)
        $letters | each {|l| $head + $l + $tail }
    } | flatten)
    let inserted = (seq 0 $n | each {|i|
        let head = ($prev | str substring 0..<$i)
        let tail = ($prev | str substring $i..)
        $letters | each {|l| $head + $l + $tail }
    } | flatten)
    let cands = ($removed ++ $changed ++ $inserted | uniq)
    $dic
    | where $it in $cands
    | where {|w| (not ($w in $wordiffs)) and (is-wordiff $wordiffs $w $dic false) }
    | sort
    | first $limit
}

print "--- WELCOME TO WORDIFF ---"
print "HOW TO PLAY: Enter a word that changes, adds, or removes exactly ONE letter."
print "Example: CAT -> COAT -> BOAT -> BOT"
print (seq 1 26 | each {"-"} | str join)

print "Initializing dictionary..."
let dic = (open --raw rsc/words.txt | lines | str trim | str lowercase | where $it =~ '^[a-z]{3,}$' | uniq | sort)

if ($dic | is-empty) {
    print "Dictionary could not be loaded. Please ensure 'rsc/words.txt' exists."
} else {
    # The start word must be three or four letters long
    if not ($start_word in $dic) or (($start_word | str length) not-in [3 4]) { error make {msg: "bad start word"} }
    mut wordiffs = [$start_word]

    mut pos = 0
    let prompt = "Space separated list of contestants (leave empty for single player): "
    let line = ($scripted_input | get $pos)
    $pos += 1
    print $"($prompt)($line)"
    let names = ($line | str trim)
    let players = if ($names | is-empty) { ["User"] } else { $names | split row -r '\s+' | each {|n| capitalize $n } }
    print $"\nStarting word: ($start_word)"

    mut turn = 0
    loop {
        let name = ($players | get ($turn mod ($players | length)))
        $turn += 1
        let line = ($scripted_input | get $pos)
        $pos += 1
        print ($name + " (" + ($wordiffs | last) + "): " + $line)
        let word = ($line | str trim | str lowercase)
        if (is-wordiff $wordiffs $word $dic true) {
            $wordiffs = ($wordiffs | append $word)
        } else {
            print $"\nGAME OVER ($name)!"
            let suggestions = (could-have-got $wordiffs $dic 10)
            if not ($suggestions | is-empty) {
                print $"You could have used: ($suggestions | str join ', ')"
            }
            break
        }
    }
}
