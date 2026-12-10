# Original example from this collection (not a Rosetta Code task): miniMiner
# Transliterated from main_py.py.
def mine [text: string, difficulty: string, start_nonce: int, step_by: int, limit: int] {
    mut nonce = $start_nonce
    while $nonce < $limit {
        # Create the input string: "Rosetta code" + nonce
        let input_str = $"($text)($nonce)"

        # Double SHA-256: the second hash is of the raw bytes of the first
        let final_hash = ($input_str | hash sha256 --binary | hash sha256 --binary | encode hex --lower)

        if ($final_hash | str starts-with $difficulty) {
            return $nonce
        }

        $nonce += $step_by
    }
    null
}

def main [] {
    let text = "Rosetta code"
    let difficulty = "000000"
    let range_limit = 13000000

    # PASS 1: EVEN
    print "Starting PASS 1: Even numbers only..."
    let even = (mine $text $difficulty 0 2 $range_limit)
    if $even != null {
        print $"Success! Found in Even Pass. Nonce: ($even)"
        return
    }

    # PASS 2: ODD
    print "Even Pass failed. Starting PASS 2: Odd numbers only..."
    let odd = (mine $text $difficulty 1 2 $range_limit)
    if $odd != null {
        print $"Success! Found in Odd Pass. Nonce: ($odd)"
        return
    }

    print $"No hash found within the range 0-($range_limit)"
}
