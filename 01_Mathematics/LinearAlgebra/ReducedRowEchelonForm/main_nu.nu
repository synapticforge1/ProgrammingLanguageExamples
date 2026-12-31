# Rosetta Code: Reduced row echelon form - https://rosettacode.org/wiki/Reduced_row_echelon_form
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.

# a float prints like Python: the values are whole numbers, so one decimal (into string --decimals 1 keeps the sign of a negative zero)
def fmt [x: float] {
    $x | into string --decimals 1
}

def rref [m: list] {
    mut M = $m
    let rowCount = ($M | length)
    let columnCount = ($M | get 0 | length)
    mut lead = 0
    for r in 0..<$rowCount {
        if $lead >= $columnCount { break }
        mut i = $r
        mut done = false
        while ($M | get $i | get $lead) == 0.0 {
            $i += 1
            if $i == $rowCount {
                $i = $r
                $lead += 1
                if $columnCount == $lead { $done = true; break }
            }
        }
        if $done { break }
        let ri = ($M | get $i)
        let rr = ($M | get $r)
        $M = ($M | update $i $rr | update $r $ri)
        let lv = ($M | get $r | get $lead)
        $M = ($M | update $r ($M | get $r | each {|x| $x / $lv }))
        let pr = ($M | get $r)
        let ld = $lead
        for k in 0..<$rowCount {
            if $k != $r {
                let lv2 = ($M | get $k | get $ld)
                let row = ($M | get $k)
                $M = ($M | update $k ($row | zip $pr | each {|p| ($p | get 0) - $lv2 * ($p | get 1) }))
            }
        }
        $lead += 1
    }
    $M
}

let mtx = rref [[1.0 2.0 -1.0 -4.0] [2.0 3.0 -1.0 -11.0] [-2.0 0.0 -3.0 22.0]]
for rw in $mtx {
    print $"[($rw | each {|v| fmt $v } | str join ', ')]"
}
