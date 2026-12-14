# Rosetta Code: RSA code - https://rosettacode.org/wiki/RSA_code
# Based on the Rosetta Code Julia solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
function rsaencode(clearmsg::AbstractString, nmod::Integer, expub::Integer)
    bytes = parse(BigInt, "0x" * bytes2hex(collect(UInt8, clearmsg)))
    return powermod(bytes, expub, nmod)
end

function rsadecode(cryptmsg::Integer, nmod::Integer, dsecr::Integer)
    decoded = powermod(cryptmsg, dsecr, nmod)
    return decoded, join(Char.(hex2bytes(string(decoded, base = 16))))
end

show_line(label, value) = println(rpad(label, 24), " ", value)

msg = "Rosetta Code!"
nmod = big"9516311845790656153499716760847001433441357"
expub = 65537
dsecr = big"5617843187844953170308463622230283376298685"

show_line("message", msg)
show_line("hex data", "b'" * bytes2hex(collect(UInt8, msg)) * "'")
plain = parse(BigInt, "0x" * bytes2hex(collect(UInt8, msg)))
show_line("plain text integer", plain)
plain > nmod && error("plain text too large for key")
encoded = rsaencode(msg, nmod, expub)
show_line("encrypted text integer", encoded)
decoded, text = rsadecode(encoded, nmod, dsecr)
show_line("decrypted text integer", decoded)
show_line("message", text)
