# Original example from this collection (not a Rosetta Code task): TranspositionCipher
# Transliterated from main_py.py.
function encrypt_transposition(key, message)
    clean = replace(message, " " => "")
    rows = cld(length(clean), key)
    padded = rpad(clean, rows * key, 'X')
    out = Char[]
    for col in 0:key-1
        for row in 0:rows-1
            push!(out, padded[col + row * key + 1])
        end
    end
    return String(out)
end

function decrypt_transposition(key, ciphertext)
    rows = cld(length(ciphertext), key)
    grid = fill(' ', length(ciphertext))
    idx = 1
    for col in 0:key-1
        for row in 0:rows-1
            index = col + row * key + 1
            if idx <= length(ciphertext)
                grid[index] = ciphertext[idx]
                idx += 1
            end
        end
    end
    return String(grid)
end

key = 4
original = "MEETMEATTHEPARK"
encrypted = encrypt_transposition(key, original)
decrypted = decrypt_transposition(key, encrypted)
println("Key:       $key")
println("Original:  $original")
println("Encrypted: $encrypted")
println("Decrypted: $decrypted")
