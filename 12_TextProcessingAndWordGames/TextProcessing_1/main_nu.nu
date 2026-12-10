# Rosetta Code: Text processing/1 - https://rosettacode.org/wiki/Text_processing/1
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# x (>= 0) rounded to 3 decimals exactly from its binary value, ties to even (like C and Python;
# Nu's own rounding works on the shortest decimal form and rounds ties up).
def f3 [x: float] {
    let bits = ($x | into binary | into int --endian little)
    let ex = (($bits | bits shr 52) | bits and 2047)
    mut mant = ($bits | bits and 4503599627370495)
    if $ex != 0 { $mant = ($mant | bits or 4503599627370496) }
    let e = (if $ex == 0 { 1 } else { $ex }) - 1075
    let n = $mant * 1000
    let s = -$e
    mut q = 0
    if $s < 63 {
        $q = ($n | bits shr $s)
        let r = $n - ($q | bits shl $s)
        let half = (1 | bits shl ($s - 1))
        if $r > $half or ($r == $half and ($q mod 2) == 1) { $q = $q + 1 }
    }
    let frac = ($q mod 1000 | into string | fill --alignment right --character '0' --width 3)
    $"($q // 1000).($frac)"
}

def pad [s: string, w: int] { $s | fill --alignment right --width $w }

mut grand_total = 0.0
mut readings = 0
mut date = ""
mut run = 0
mut max_run = -1
mut finish_line = ""

for raw in (open --raw rsc/readings.txt | lines) {
    let fields = ($raw | str trim | split row --regex '\s+')
    if ($fields | length) == 1 and ($fields | first) == "" { continue }
    $date = ($fields | first)
    if ($fields | length) == 49 {
        mut accept = 0
        mut total = 0.0
        for i in (seq 1 2 47) {
            if (($fields | get ($i + 1)) | into int) >= 1 {
                $accept += 1
                $total += (($fields | get $i) | into float)
                if $run > $max_run {
                    $max_run = $run
                    $finish_line = $date
                }
                $run = 0
            } else {
                $run += 1
            }
        }
        $grand_total += $total
        $readings += $accept
        let avg = if $accept > 0 { $total / $accept } else { 0.0 }
        print $"Line:  ($date)  Reject: (pad ((24 - $accept) | into string) 2)  Accept: (pad ($accept | into string) 2)  Line_tot: (pad (f3 $total) 7)  Line_avg: (pad (f3 $avg) 7)"
    } else {
        print $"Line:  ($date) does not have 49 fields and has been ignored"
    }
}

if $run > $max_run {
    $max_run = $run
    $finish_line = $date
}

let average = if $readings > 0 { $grand_total / $readings } else { 0.0 }
print "\nFile     = readings.txt"
print $"Total    = (pad (f3 $grand_total) 7)"
print $"Readings = ($readings)"
print $"Average  = (f3 $average | fill --alignment left --width 7)"
print $"\nMaximum run of ($max_run) consecutive false readings"
print $"ends at line starting with date: ($finish_line)"
