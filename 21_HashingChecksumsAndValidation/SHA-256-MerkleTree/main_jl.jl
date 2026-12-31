# Rosetta Code: SHA-256 Merkle tree - https://rosettacode.org/wiki/SHA-256_Merkle_tree
# Based on the Rosetta Code Julia solution (GFDL 1.3), adapted to the shared test data (the page's code has a syntax error, fixed here). See ATTRIBUTION.md.
using SHA

function merkletree(filename="rsc/title.png", blocksize=1024)
    bytes = read(filename)
    len = length(bytes)
    hsh = [sha256(view(bytes, i:min(i+blocksize-1, len))) for i in 1:blocksize:len]
    len = length(hsh)
    while len > 1
        hsh = [i == len ? hsh[i] : sha256(vcat(hsh[i], hsh[i + 1])) for i in 1:2:len]
        len = length(hsh)
    end
    return bytes2hex(hsh[1])
end

println(merkletree())
