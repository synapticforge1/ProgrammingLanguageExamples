# Rosetta Code: Parsing/RPN calculator algorithm - https://rosettacode.org/wiki/Parsing/RPN_calculator_algorithm
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# The stack prints as main_py does: a list of floats in Python's repr (shortest text, ".0" on whole numbers).
def repr [v: float] {
    let s = ($v | into string)
    if ($s | str contains ".") or ($s | str contains "e") { $s } else { $"($s).0" }
}

mut a = []
for c in ("3 4 2 * 1 5 - 2 3 ^ ^ / +" | split row " ") {
    if $c in ["+" "-" "*" "/" "^"] {
        let x = ($a | last)
        let y = ($a | drop 1 | last)
        $a = ($a | drop 2)
        let r = (match $c {
            "+" => { $y + $x }
            "-" => { $y - $x }
            "*" => { $y * $x }
            "/" => { $y / $x }
            _ => { $y ** $x }
        })
        $a = ($a | append $r)
    } else {
        $a = ($a | append ($c | into float))
    }
    print $"($c) [($a | each {|v| repr $v } | str join ', ')]"
}
