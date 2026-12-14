# Rosetta Code: Huffman coding - https://rosettacode.org/wiki/Huffman_coding
# Based on the Rosetta Code Julia solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
# Queue ties break on the lowest symbol (as in the Python version), so every language prints the same table.
abstract type HuffmanTree end

struct HuffmanLeaf <: HuffmanTree
    ch::Char
    freq::Int
end

struct HuffmanNode <: HuffmanTree
    freq::Int
    ch::Char    # first symbol of the subtree: the tie-break
    left::HuffmanTree
    right::HuffmanTree
end

function makefreqdict(s::String)
    d = Dict{Char, Int}()
    for c in s
        if !haskey(d, c)
            d[c] = 1
        else
            d[c] += 1
        end
    end
    d
end

function huffmantree(ftable::Dict)
    trees::Vector{HuffmanTree} = [HuffmanLeaf(ch, fq) for (ch, fq) in ftable]
    while length(trees) > 1
        sort!(trees, lt = (x, y) -> (x.freq, x.ch) < (y.freq, y.ch), rev = true)
        least = pop!(trees)
        nextleast = pop!(trees)
        push!(trees, HuffmanNode(least.freq + nextleast.freq, least.ch, least, nextleast))
    end
    trees[1]
end

collectencoding!(rows, lf::HuffmanLeaf, code) = push!(rows, (lf.ch, lf.freq, code))

function collectencoding!(rows, nd::HuffmanNode, code)
    collectencoding!(rows, nd.left, code * '0')
    collectencoding!(rows, nd.right, code * '1')
end

const msg = "this is an example for huffman encoding"

rows = Tuple{Char, Int, String}[]
collectencoding!(rows, huffmantree(makefreqdict(msg)), "")
sort!(rows, by = r -> (length(r[3]), r[1]))   # shortest code first, then by symbol

println("Symbol\tWeight\tHuffman Code")
for (ch, fq, code) in rows
    println(ch, "\t\t", fq, "\t\t", code)
end
