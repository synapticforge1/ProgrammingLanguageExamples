# Rosetta Code: Word frequency - https://rosettacode.org/wiki/Word_frequency
# Adapted from the Rosetta Code Julia solution (GFDL 1.3), updated to use only the standard library (no FreqTables). See ATTRIBUTION.md.
using Printf

text = lowercase(read("rsc/les_mis_135-0.txt", String))
# Letters, digits and underscore (Unicode-aware, like Python's \w)
index = Dict{String,Int}()
words = String[]
counts = Int[]
for m in eachmatch(r"[\p{L}\p{N}_]+", text)
    w = m.match
    i = get(index, w, 0)
    if i == 0
        push!(words, w)
        push!(counts, 1)
        index[w] = length(words)
    else
        counts[i] += 1
    end
end
# sortperm with rev=true on the counts is stable, so ties keep first-seen order
order = sortperm(counts; rev=true, alg=MergeSort)
@printf("%10s %6s\n", "WORD", "COUNT")
for i in order[1:10]
    @printf("%10s %6d\n", words[i], counts[i])
end
