# Rosetta Code: Multisplit - https://rosettacode.org/wiki/Multisplit
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
def multisplit [text: string, sep: list<string>] {
    let n = ($text | str length)
    mut matches = []
    mut lastmatch = 0
    mut i = 0
    while $i < $n {
        let rest = ($text | str substring $i..)
        mut matched = false
        for j in 0..<($sep | length) {
            let s = ($sep | get $j)
            if (not $matched) and ($rest | str starts-with $s) {
                if $i > $lastmatch {
                    $matches = ($matches | append ("'" + ($text | str substring $lastmatch..<$i) + "'"))
                }
                $matches = ($matches | append ("(" + ($j | into string) + ", " + ($i | into string) + ")"))
                $i = $i + ($s | str length)
                $lastmatch = $i
                $matched = true
            }
        }
        if not $matched { $i = $i + 1 }
    }
    if $i > $lastmatch {
        $matches = ($matches | append ("'" + ($text | str substring $lastmatch..<$i) + "'"))
    }
    "[" + ($matches | str join ", ") + "]"
}

print (multisplit "a!===b=!=c" ["==" "!=" "="])
print (multisplit "a!===b=!=c" ["!=" "==" "="])
