# Rosetta Code: Bifid cipher - https://rosettacode.org/wiki/Bifid_cipher
# Transliterated from main_java.java (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.

# Side of the square: ceil(sqrt(len))
def side [alpha: string] {
    let len = (($alpha | split chars) | length)
    if $len == 25 { 5 } else if $len == 36 { 6 } else { $len | math sqrt | math ceil | into int }
}

# Position of a letter in the square (J shares the cell of I in a 5 x 5 square), or -1 when it is not there.
def find [alpha: string, ch: string] {
    let n = (side $alpha)
    let c = (if $n == 5 and $ch == "J" { "I" } else { $ch })
    ($alpha | split chars) | enumerate | where item == $c | get index | append (-1) | first
}

# Letters that are not in the square (spaces) are ignored.
def positions [alpha: string, text: string] {
    $text | split chars | each {|ch| find $alpha $ch } | where {|i| $i >= 0 }
}

def encrypt [text: string, alpha: string] {
    let n = (side $alpha)
    let cells = ($alpha | split chars)
    let idx = (positions $alpha $text)
    let rows = ($idx | each {|i| $i // $n })
    let cols = ($idx | each {|i| $i mod $n })
    let combined = ($rows | append $cols)
    0..<(($combined | length) // 2)
        | each {|k| $cells | get (($combined | get (2 * $k)) * $n + ($combined | get (2 * $k + 1))) }
        | str join
}

def decrypt [text: string, alpha: string] {
    let n = (side $alpha)
    let cells = ($alpha | split chars)
    let idx = (positions $alpha $text)
    let flat = ($idx | each {|i| [($i // $n), ($i mod $n)] } | flatten)
    let middle = (($flat | length) // 2)
    let rows = ($flat | first $middle)
    let cols = ($flat | skip $middle)
    0..<$middle
        | each {|k| $cells | get (($rows | get $k) * $n + ($cols | get $k)) }
        | str join
}

# Print the square the way Python's pprint prints a tuple of tuples.
def display [alpha: string] {
    let n = (side $alpha)
    let cells = ($alpha | split chars)
    for r in 0..<$n {
        let row = ($cells | skip ($r * $n) | first $n | each {|c| $"'($c)'" } | str join ", ")
        let start = (if $r == 0 { "((" } else { " (" })
        let end = (if $r == ($n - 1) { "))" } else { ")," })
        print ($start + $row + $end)
    }
}

def run-test [message: string, alpha: string] {
    display $alpha
    print $"Message  : ($message)"
    let encrypted = (encrypt $message $alpha)
    print $"Encrypted: ($encrypted)"
    print $"Decrypted: (decrypt $encrypted $alpha)"
    print ""
}

let text = "The invasion will start on the first of January"
let typical = "ABCDEFGHIKLMNOPQRSTUVWXYZ"
run-test "ATTACKATDAWN" $typical
run-test "FLEEATONCE" "BGWKZQPNDSIOAXEFCLUMTHYVR"
run-test "FLEEATONCE" $typical
run-test ($text | str upcase | str replace --all "J" "I") "PLAYFIREXMBCDGHKNOQSTUVWZ"
run-test ($text | str upcase) "ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789"
