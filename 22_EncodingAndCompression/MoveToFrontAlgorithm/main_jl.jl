# Rosetta Code: Move-to-front algorithm - https://rosettacode.org/wiki/Move-to-front_algorithm
# Based on the Rosetta Code Julia solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
function encodeMTF(str::AbstractString, symtable::Vector{Char}=collect('a':'z'))
    function encode(ch::Char)
        r = findfirst(isequal(ch), symtable)
        deleteat!(symtable, r)
        prepend!(symtable, ch)
        return r - 1 # zero-indexed, as the task asks
    end
    collect(encode(ch) for ch in str)
end

function decodeMTF(arr::Vector{Int}, symtable::Vector{Char}=collect('a':'z'))
    function decode(i::Int)
        r = symtable[i + 1]
        deleteat!(symtable, i + 1)
        prepend!(symtable, r)
        return r
    end
    join(decode(i) for i in arr)
end

testset = ["broood", "bananaaa", "hiphophiphop"]
encoded = encodeMTF.(testset)
decoded = decodeMTF.(encoded)
for (str, enc, dec) in zip(testset, encoded, decoded)
    println(lpad("'$str'", 14), " encodes to $enc, decodes back to '$dec'")
    @assert str == dec "Whoops!"
end
