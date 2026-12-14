# Rosetta Code: Bacon cipher - https://rosettacode.org/wiki/Bacon_cipher
# Based on the Rosetta Code Julia solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
# The 5-bit table is the page's (a-z counted in binary) with ' ' as BBBAA, the cover text is the shared message
# and the page's IterTools dependency is replaced by plain ranges.
module BaconCipher

const text = """bacon's cipher is a method of steganography created by francis bacon. this task is to implement a program for encryption and decryption of plaintext using the simple alphabet of the baconian cipher or some other kind of representation of this alphabet (make anything signify anything). the baconian alphabet may optionally be extended to encode all lower case characters individually and/or adding a few punctuation characters such as the space."""

const lc2bin = merge(
    Dict{Char,String}(ch => lpad(string(i - 1, base=2), 5, '0') for (i, ch) in enumerate('a':'z')),
    Dict{Char,String}(' ' => "11100"))
const bin2lc = Dict{String,Char}(v => k for (k, v) in lc2bin)

# any non-letter in the secret message is coded as the space code
to5binary(msg::AbstractString) = collect(ch == '1' for lt in lowercase(msg)
                                         for ch in lc2bin[haskey(lc2bin, lt) ? lt : ' '])

function encrypt(msg::AbstractString, text::AbstractString=text)::String
    bin5 = to5binary(msg)
    tlist = collect(Char, lowercase(text))
    out = IOBuffer()
    for capitalise in bin5
        while !isempty(tlist)
            ch = popfirst!(tlist)
            if isletter(ch)
                if capitalise
                    ch = uppercase(ch)
                end
                print(out, ch)
                break
            else
                print(out, ch)
            end
        end
    end
    return String(take!(out))
end

function decrypt(text::AbstractString)::String
    binary = Char[]
    out    = IOBuffer()
    for ch in text
        if isletter(ch)
            push!(binary, ifelse(isuppercase(ch), '1', '0'))
            if length(binary) == 5
                print(out, bin2lc[join(binary)])
                empty!(binary)
            end
        end
    end
    return String(take!(out))
end

end  # module BaconCipher

let msg = "the quick brown fox jumps over the lazy dog"
    enc = BaconCipher.encrypt(msg)
    dec = BaconCipher.decrypt(enc)
    println("Cipher text ->\n", enc)
    println("\nHidden text ->\n", dec)
end
