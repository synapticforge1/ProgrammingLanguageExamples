# Rosetta Code: Convert seconds to compound duration - https://rosettacode.org/wiki/Convert_seconds_to_compound_duration
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
def duration [seconds: int] {
    mut rest = $seconds
    mut t = []
    for dm in [60 60 24 7] {
        $t = ($t | prepend ($rest mod $dm))
        $rest = ($rest // $dm)
    }
    $t = ($t | prepend $rest)
    let units = [wk d hr min sec]
    mut parts = []
    for i in 0..<5 {
        let num = ($t | get $i)
        if $num != 0 {
            $parts = ($parts | append $"($num) ($units | get $i)")
        }
    }
    $parts | str join ", "
}

for seconds in [7259 86400 6000000] {
    print $"($seconds | into string | fill --alignment right --width 7) sec = (duration $seconds)"
}
