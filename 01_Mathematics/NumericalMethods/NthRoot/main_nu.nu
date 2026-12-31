# Rosetta Code: Nth root - https://rosettacode.org/wiki/Nth_root
# Transliterated from main_py.py (the Rosetta Code Nu solution calculates x ** (1 / n) instead of the root algorithm the task asks for). Task text: GFDL 1.3. See ATTRIBUTION.md.
# A double holds about 17 significant digits; the digits printed after that are the exact value of that double, not of the root (as in main_py.py).

def nth_root [precision: int, n: int, x: int] {
    mut a = $x / $n
    mut b = 0.0
    let threshold = 1 / (10.0 ** $precision)
    loop {
        # Newton's method: b = (1/n) * ((n-1)*a + x/(a**(n-1)))
        $b = (1 / $n) * (($n - 1) * $a + $x / ($a ** ($n - 1)))
        # Note (Nu 0.118): floats within 2.2e-16 of each other compare as equal (0.0 < 1e-20 is false), so the quotient is compared with 1.
        if (($a - $b) | math abs) / $threshold < 1 { break }
        $a = $b
    }
    $b
}

def root_name [n: int] {
    match $n {
        1 => "identity"
        2 => "square root"
        3 => "cube root"
        _ => $"($n)th root"
    }
}

def print_nth_root_table [header: string, inputs: list] {
    print $header
    print ("" | fill --character "-" --width 50)
    for t in $inputs {
        let desc = $"(root_name $t.1) of ($t.2) at precision ($t.0)"
        let result = (nth_root $t.0 $t.1 $t.2 | into string --decimals $t.0)
        print $"($desc | fill --width 40) -> ($result)"
    }
}

print_nth_root_table "Nth Root:" [[10 5 34] [20 10 42] [30 2 5]]
