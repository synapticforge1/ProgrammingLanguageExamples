# Rosetta Code: Caesar cipher - https://rosettacode.org/wiki/Caesar_cipher
# Based on the Rosetta Code Julia solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
# Caeser cipher
# Julia 1.5.4
# author: manuelcaeiro | https://github.com/manuelcaeiro

function csrcipher(text, key)
    ciphtext = ""
    for l in text
        numl = Int(l)
        ciphnuml = numl + key
        if numl in 65:90
            if ciphnuml > 90
                rotciphnuml = ciphnuml - 26
                ciphtext = ciphtext * Char(rotciphnuml)
            else
                ciphtext = ciphtext * Char(ciphnuml)
            end
        elseif numl in 97:122
            if ciphnuml > 122
                rotciphnuml = ciphnuml - 26
                ciphtext = ciphtext * Char(rotciphnuml)
            else
                ciphtext = ciphtext * Char(ciphnuml)
            end
        else
            ciphtext = ciphtext * Char(numl)
        end
    end
    return ciphtext
end

# The task's own example: key 2 encrypts "HI" to "JK", key 20 encrypts it to "BC".
println(csrcipher("HI", 2))
println(csrcipher("HI", 20))

text = "The quick brown fox jumped over the lazy dogs"; key = 11
println(text)
enc = csrcipher(text, key)
println(enc)
println(csrcipher(enc, 26 - key))
