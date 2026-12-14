# Rosetta Code: Vigenère cipher - https://rosettacode.org/wiki/Vigen%C3%A8re_cipher
# Based on the Rosetta Code Julia solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
→(a::Char, b::Char, ± = +) = 'A'+((a-'A')±(b-'A')+26)%26
←(a::Char, b::Char) = →(a,b,-)

cleanup(str) = filter(a-> a in 'A':'Z', collect(uppercase.(str)))
match_length(word, len) = repeat(word,len)[1:len]

function →(message::String, codeword::String, ↔ = →)
    plaintext = cleanup(message)
    key = match_length(cleanup(codeword),length(plaintext))
    return String(plaintext .↔ key)
end

←(message::String, codeword::String) = →(message,codeword,←)

text = "Beware the Jabberwock, my son! The jaws that bite, the claws that catch!"
key = "VIGENERECIPHER"
cyphertext = text → key
println(text)
println("Encrypted: ", cyphertext)
println("Decrypted: ", cyphertext ← key)
