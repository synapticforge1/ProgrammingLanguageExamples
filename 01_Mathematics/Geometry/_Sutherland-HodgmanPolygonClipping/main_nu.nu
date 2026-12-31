# Rosetta Code: Sutherland-Hodgman polygon clipping - https://rosettacode.org/wiki/Sutherland-Hodgman_polygon_clipping
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.

# each value rounded to 14 significant digits (D74), an exact tie going to the even digit: scale so the value has 14
# digits before the point, round that, scale back (assumes 1e-9 < |x| < 1e14, where the scale is an exact power of ten);
# Nu prints a float in the shortest form, without ".0" on a whole number, so that is added
def fmt [x: float] {
    let a = ($x | math abs)
    mut s = 1.0
    while ($a * $s) < 1e13 { $s = $s * 10.0 }
    while ($a * $s) >= 1e14 { $s = $s / 10.0 }
    let v = $a * $s
    mut n = ($v | math floor)
    let d = $v - $n
    if $d > 0.5 or ($d == 0.5 and ($n mod 2) == 1) { $n = $n + 1 }
    let out = $n / $s
    let t = ((if $x < 0 { -$out } else { $out }) | into string)
    if ($t | str contains ".") or ($t | str contains "e") { $t } else { $"($t).0" }
}

def is_inside [a: list<float>, b: list<float>, c: list<float>] {
    (($b | get 0) - ($a | get 0)) * (($c | get 1) - ($a | get 1)) > (($b | get 1) - ($a | get 1)) * (($c | get 0) - ($a | get 0))
}

def get_intersection [a: list<float>, b: list<float>, p: list<float>, q: list<float>] {
    let a1 = (($b | get 1) - ($a | get 1))
    let b1 = (($a | get 0) - ($b | get 0))
    let c1 = $a1 * ($a | get 0) + $b1 * ($a | get 1)
    let a2 = (($q | get 1) - ($p | get 1))
    let b2 = (($p | get 0) - ($q | get 0))
    let c2 = $a2 * ($p | get 0) + $b2 * ($p | get 1)
    let d = $a1 * $b2 - $a2 * $b1
    [(($b2 * $c1 - $b1 * $c2) / $d), (($a1 * $c2 - $a2 * $c1) / $d)]
}

def clip_polygon [subject: list<list<float>>, clipper: list<list<float>>] {
    mut result = $subject
    let len_clipper = ($clipper | length)
    for i in 0..<$len_clipper {
        let input_list = $result
        $result = []
        let len_input = ($input_list | length)
        let a = ($clipper | get (($i + $len_clipper - 1) mod $len_clipper))
        let b = ($clipper | get $i)
        for j in 0..<$len_input {
            let p = ($input_list | get (($j + $len_input - 1) mod $len_input))
            let q = ($input_list | get $j)
            if (is_inside $a $b $q) {
                if not (is_inside $a $b $p) {
                    $result = ($result | append [(get_intersection $a $b $p $q)])
                }
                $result = ($result | append [$q])
            } else if (is_inside $a $b $p) {
                $result = ($result | append [(get_intersection $a $b $p $q)])
            }
        }
    }
    $result
}

# hundredths as an integer, so every language writes the same text: 116.67
def num2 [n: int] {
    let r = ($n mod 100)
    if $r < 10 { $"0($r)" } else { $"($r)" }
}

def svg_path [pts: list<list<float>>] {
    let parts = ($pts | enumerate | each {|e|
        let x = ((($e.item | get 0) * 100.0 + 0.5) | math floor | into int)
        let y = ((($e.item | get 1) * 100.0 + 0.5) | math floor | into int)
        let c = (if $e.index == 0 { "M" } else { "L" })
        $"($c) ($x // 100).(num2 $x) ($y // 100).(num2 $y)"
    })
    $"($parts | str join ' ') Z"
}

let subject = [[50.0 150.0] [200.0 50.0] [350.0 150.0] [350.0 300.0] [250.0 300.0] [200.0 250.0] [150.0 350.0] [100.0 250.0] [100.0 200.0]]
let clipper = [[100.0 100.0] [300.0 100.0] [300.0 300.0] [100.0 300.0]]
let result = (clip_polygon $subject $clipper)

print "Clipped polygon:"
for p in $result {
    print $"\((fmt ($p | get 0)), (fmt ($p | get 1))\)"
}

let svg = [
    '<svg xmlns="http://www.w3.org/2000/svg" width="400" height="400" viewBox="0 0 400 400">'
    '<rect width="400" height="400" fill="white"/>'
    $'<path d="(svg_path $subject)" fill="none" stroke="blue" stroke-width="2"/>'
    $'<path d="(svg_path $clipper)" fill="none" stroke="red" stroke-width="2"/>'
    $'<path d="(svg_path $result)" fill="green" fill-opacity="0.4" stroke="green" stroke-width="1"/>'
    '</svg>'
    ''
] | str join "\n"
$svg | save --raw --force plot.svg
print "Wrote plot.svg"
