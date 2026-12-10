# Original example from this collection (not a Rosetta Code task): miniMiner
# Transliterated from main_py.py.
using SHA

function mine(text, difficulty, start_nonce, step_by, limit)
    nonce = start_nonce
    while nonce < limit
        # Create the input string: "Rosetta code" + nonce
        input_str = "$(text)$(nonce)"

        # Double SHA-256: the second hash is of the raw bytes of the first
        first_pass = sha256(input_str)
        final_hash = bytes2hex(sha256(first_pass))

        if startswith(final_hash, difficulty)
            return nonce
        end

        nonce += step_by
    end
    return nothing
end

function main()
    text = "Rosetta code"
    difficulty = "000000"
    range_limit = 13000000

    # PASS 1: EVEN
    println("Starting PASS 1: Even numbers only...")
    result = mine(text, difficulty, 0, 2, range_limit)
    if result !== nothing
        println("Success! Found in Even Pass. Nonce: $result")
        return
    end

    # PASS 2: ODD
    println("Even Pass failed. Starting PASS 2: Odd numbers only...")
    result = mine(text, difficulty, 1, 2, range_limit)
    if result !== nothing
        println("Success! Found in Odd Pass. Nonce: $result")
        return
    end

    println("No hash found within the range 0-$range_limit")
end

main()
