# Rosetta Code: Tokenize a string with escaping - https://rosettacode.org/wiki/Tokenize_a_string_with_escaping
# Transliterated from main_rs.rs (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
def tokenize [s: string] {
    mut tokens = []
    mut token = ""
    mut escaped = false
    for ch in ($s | split chars) {
        if $escaped {
            $token = $token + $ch
            $escaped = false
        } else if $ch == "^" {
            $escaped = true
        } else if $ch == "|" {
            $tokens = ($tokens | append $token)
            $token = ""
        } else {
            $token = $token + $ch
        }
    }
    $tokens | append $token
}

let tokens = tokenize "one^|uno||three^^^^|four^^^|^cuatro|"
print $"[($tokens | each {|t| $"'($t)'" } | str join ', ')]"
