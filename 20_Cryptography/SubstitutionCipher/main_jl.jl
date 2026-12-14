# Rosetta Code: Substitution cipher - https://rosettacode.org/wiki/Substitution_cipher
# Based on the Rosetta Code Julia solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
module SubstitutionCiphers

const printable = "0123456789abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ!\"#\$%&'()*+,-./:;<=>?@[\\]^_`{|}~ \t\n\r\x0b\x0c"

# shuffle with the minstd generator (start 1, state = state * 48271 mod 2147483647)
function minstd_shuffle(s::AbstractString)
    chars = collect(s)
    state = 1
    for i in length(chars):-1:2
        state = state * 48271 % 2147483647
        j = state % i + 1
        chars[i], chars[j] = chars[j], chars[i]
    end
    return String(chars)
end

const key = minstd_shuffle(printable)

function encode(s::AbstractString)
    buf = IOBuffer()
    for c in s
        print(buf, key[findfirst(==(c), printable)])
    end
    return String(take!(buf))
end

function decode(s::AbstractString)
    buf = IOBuffer()
    for c in s
        print(buf, printable[findfirst(==(c), key)])
    end
    return String(take!(buf))
end

end  # module SubstitutionCiphers

using .SubstitutionCiphers

const original = "A simple example."
const enc = SubstitutionCiphers.encode(original)
const dec = SubstitutionCiphers.decode(enc)
print("The original is: ", original, "\n")
print("Encoding it with the key: ", SubstitutionCiphers.key, "\n")
print("Gives: ", enc, "\n")
print("Decoding it by the same key gives: ", dec, "\n")
