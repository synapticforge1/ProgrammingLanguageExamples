# Rosetta Code: MD5 - https://rosettacode.org/wiki/MD5
# Transliterated from main_c.c (the Rosetta Code Julia solution needs the third-party Nettle package). Task text: GFDL 1.3. See ATTRIBUTION.md.

rol(v::UInt32, amt) = (v << amt) | (v >> (32 - amt))

function mix_function(round, a, b, c, d)
    round == 0 && return (b & c) | (~b & d)
    round == 1 && return (d & b) | (~d & c)
    round == 2 && return xor(b, c, d)
    return xor(c, b | ~d)
end

function md5(msg::Vector{UInt8})
    M = (1, 5, 3, 7)
    O = (0, 1, 5, 0)
    rots = ((7, 12, 17, 22), (5, 9, 14, 20), (4, 11, 16, 23), (6, 10, 15, 21))
    k = [UInt32(floor(abs(sin(Float64(i))) * 4294967296.0)) for i in 1:64]
    h = UInt32[0x67452301, 0xEFCDAB89, 0x98BADCFE, 0x10325476]

    mlen = length(msg)
    grps = 1 + (mlen + 8) ÷ 64
    msg2 = zeros(UInt8, 64 * grps)
    msg2[1:mlen] = msg
    msg2[mlen + 1] = 0x80
    bits = UInt64(8 * mlen)
    for i in 0:7
        msg2[64 * grps - 8 + i + 1] = UInt8((bits >> (8 * i)) & 0xff)
    end

    for grp in 0:grps-1
        w = [reinterpret(UInt32, msg2[grp*64 + 4i + 1 : grp*64 + 4i + 4])[1] for i in 0:15]
        w = [ltoh(x) for x in w]
        a, b, c, d = h
        for p in 0:3
            for q in 0:15
                g = (M[p + 1] * q + O[p + 1]) % 16
                f = b + rol(a + mix_function(p, a, b, c, d) + k[q + 16p + 1] + w[g + 1], rots[p + 1][q % 4 + 1])
                a, d, c, b = d, c, b, f
            end
        end
        h .+= UInt32[a, b, c, d]
    end

    out = UInt8[]
    for word in h, i in 0:3
        push!(out, UInt8((word >> (8 * i)) & 0xff))
    end
    return out
end

input = "Hello, World!"
digest = md5(Vector{UInt8}(codeunits(input)))
println("Original Text: ", input)
println("MD5 Hash:      ", join(string(b, base = 16, pad = 2) for b in digest))
