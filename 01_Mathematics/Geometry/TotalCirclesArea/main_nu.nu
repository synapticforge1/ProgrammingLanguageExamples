# Rosetta Code: Total circles area - https://rosettacode.org/wiki/Total_circles_area
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Float output follows D74: the bounding box and each area estimate are rounded to 14 significant digits (fmt).
# Nu is an interpreter and 900000 points are slow, so base 2 of the Van der Corput sequence reads two 1024-entry table lookups
# (every term is a sum of powers of two, exact in a double, so the values are identical to the digit loop) and the circle test
# loops over a list with for; base 3 keeps the digit loop of main_py.py.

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

# Van der Corput sequence, term n in the given base
def vdc [n: int, base: int] {
    mut v = 0.0
    mut denom = 1.0
    mut t = $n
    let b = ($base | into float)
    while $t > 0 {
        $denom = $denom * $b
        $v = $v + (($t mod $base) / $denom)
        $t = $t // $base
    }
    $v
}

# [min x, max x, min y, max y] of the circles (each a record x, y, r)
def bounding_box [cs: list] {
    mut minx = 1e300
    mut maxx = -1e300
    mut miny = 1e300
    mut maxy = -1e300
    for c in $cs {
        $minx = ([$minx ($c.x - $c.r)] | math min)
        $maxx = ([$maxx ($c.x + $c.r)] | math max)
        $miny = ([$miny ($c.y - $c.r)] | math min)
        $maxy = ([$maxy ($c.y + $c.r)] | math max)
    }
    [$minx $maxx $miny $maxy]
}

def circle_is_in_circle [c1: record, c2: record] {
    let dx = $c2.x - $c1.x
    let dy = $c2.y - $c1.y
    ($dx * $dx + $dy * $dy) <= (($c1.r - $c2.r) * ($c1.r - $c2.r))
}

def remove_covered_circles [circles: list] {
    mut cs = $circles
    mut i = 0
    while $i < ($cs | length) {
        mut j = ($cs | length) - 1
        while $j > $i {
            if (circle_is_in_circle ($cs | get $i) ($cs | get $j)) {
                $cs = ($cs | drop nth $j)
            }
            $j = $j - 1
        }
        $i = $i + 1
    }
    $cs
}

let circles = [
    { x: 1.6417233788, y: 1.6121789534, r: 0.0848270516 }
    { x: -1.4944608174, y: 1.2077959613, r: 1.1039549836 }
    { x: 0.6110294452, y: -0.6907087527, r: 0.9089162485 }
    { x: 0.3844862411, y: 0.2923344616, r: 0.2375743054 }
    { x: -0.2495892950, y: -0.3832854473, r: 1.0845181219 }
    { x: 1.7813504266, y: 1.6178237031, r: 0.8162655711 }
    { x: -0.1985249206, y: -0.8343333301, r: 0.0538864941 }
    { x: -1.7011985145, y: -0.1263820964, r: 0.4776976918 }
    { x: -0.4319462812, y: 1.4104420482, r: 0.7886291537 }
    { x: 0.2178372997, y: -0.9499557344, r: 0.0357871187 }
    { x: -0.6294854565, y: -1.3078893852, r: 0.7653357688 }
    { x: 1.7952608455, y: 0.6281269104, r: 0.2727652452 }
    { x: 1.4168575317, y: 1.0683357171, r: 1.1016025378 }
    { x: 1.4637371396, y: 0.9463877418, r: 1.1846214562 }
    { x: -0.5263668798, y: 1.7315156631, r: 1.4428514068 }
    { x: -1.2197352481, y: 0.9144146579, r: 1.0727263474 }
    { x: -0.1389358881, y: 0.1092805780, r: 0.7350208828 }
    { x: 1.5293954595, y: 0.0030278255, r: 1.2472867347 }
    { x: -0.5258728625, y: 1.3782633069, r: 1.3495508831 }
    { x: -0.1403562064, y: 0.2437382535, r: 1.3804956588 }
    { x: 0.8055826339, y: -0.0482092025, r: 0.3327165165 }
    { x: -0.6311979224, y: 0.7184578971, r: 0.2491045282 }
    { x: 1.4685857879, y: -0.8347049536, r: 1.3670667538 }
    { x: -0.6855727502, y: 1.6465021616, r: 1.0593087096 }
    { x: 0.0152957411, y: 0.0638919221, r: 0.9771215985 }
] | sort-by r --reverse

print $"Originally ($circles | length) circles"
let bb = (bounding_box $circles)
print $"Bounding box: \((fmt ($bb | get 0)), (fmt ($bb | get 1)), (fmt ($bb | get 2)), (fmt ($bb | get 3))\)"
let kept = (remove_covered_circles $circles)
print $"  down to ($kept | length)  due to some being wholly covered by others"

let bb = (bounding_box $kept)
let minx = ($bb | get 0)
let maxx = ($bb | get 1)
let miny = ($bb | get 2)
let maxy = ($bb | get 3)
let circ = ($kept | each {|c| [($c.x - $minx) ($c.y - $miny) ($c.r * $c.r)] })
let table2 = (0..1023 | each {|m| vdc $m 2 })
let scalex = $maxx - $minx
let scaley = $maxy - $miny
mut pcount = 0
mut inside = 0
mut last = ""

loop {
    $pcount = $pcount + 1
    let n = $pcount - 1
    let px = (($table2 | get ($n mod 1024)) + (($table2 | get ($n // 1024)) / 1024.0)) * $scalex
    let py = (vdc $n 3) * $scaley
    for c in $circ {
        let dx = $px - $c.0
        let dy = $py - $c.1
        if ($dx * $dx + $dy * $dy) <= $c.2 {
            $inside = $inside + 1
            break
        }
    }
    if ($pcount mod 100000) == 0 {
        let area = ($inside / $pcount) * $scalex * $scaley
        let num = ($pcount | into string | fill --alignment right --width 8)
        print $"Points: ($num), Area estimate: (fmt $area)"
        let cur = ($area | into string --decimals 4)
        if $cur == $last { break }
        $last = $cur
    }
}

print $"The value has settled to ($last)"
