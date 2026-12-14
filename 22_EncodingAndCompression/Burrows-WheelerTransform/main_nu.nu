# Rosetta Code: Burrows–Wheeler transform - https://rosettacode.org/wiki/Burrows%E2%80%93Wheeler_transform
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const STX = (char --integer 2)
const ETX = (char --integer 3)

# Sort rows as plain code-point text (Nu's default sort is the same for these ASCII rows).
def bwt [s: string] {
    if ($s | str contains $STX) or ($s | str contains $ETX) {
        error make { msg: "String can't contain STX or ETX" }
    }
    let ss = $"($STX)($s)($ETX)"
    let n = ($ss | str length)
    let table = (0..<$n | each {|i| ($ss | str substring $i..) + ($ss | str substring ..<$i) } | sort)
    $table | each {|row| $row | str substring ($n - 1).. } | str join ''
}

def ibwt [r: string] {
    let n = ($r | str length)
    let chars = ($r | split chars)
    mut table = (0..<$n | each { '' })
    for _ in 0..<$n {
        $table = ($table | enumerate | each {|e| ($chars | get $e.index) + $e.item } | sort)
    }
    let row = ($table | where {|x| $x | str ends-with $ETX } | first)
    $row | str substring 1..<($n - 1)
}

def make-printable [s: string] {
    $s | str replace --all $STX '^' | str replace --all $ETX '|'
}

let tests = [
    "banana"
    "appellee"
    "dogwood"
    "TO BE OR NOT TO BE OR WANT TO BE OR NOT?"
    "SIX.MIXED.PIXIES.SIFT.SIXTY.PIXIE.DUST.BOXES"
    $"($STX)ABC($ETX)"
]

for test in $tests {
    print (make-printable $test)
    try {
        let r = (bwt $test)
        print $" --> (make-printable $r)"
        print $" --> (ibwt $r)\n"
    } catch {|e|
        print $" --> ($e.msg)"
    }
}
