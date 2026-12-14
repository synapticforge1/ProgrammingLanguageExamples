# Original example from this collection (not a Rosetta Code task): SHA1Vault
# Transliterated from main_py.py. Julia's standard library has SHA (the SHA stdlib package).
using SHA

# XOR each byte of data with the SHA-1 of the key, repeating the 20-byte mask.
function sha1_xor(data::Vector{UInt8}, key::String)
    mask = sha1(key)
    return UInt8[b ⊻ mask[mod1(i, length(mask))] for (i, b) in enumerate(data)]
end

text = "Default Secret Message"
key = "standard-key"
enc = sha1_xor(Vector{UInt8}(text), key)
dec = sha1_xor(enc, key)
println("Message:   ", text)
println("Encrypted: ", bytes2hex(enc))
println("Decrypted: ", String(dec))
