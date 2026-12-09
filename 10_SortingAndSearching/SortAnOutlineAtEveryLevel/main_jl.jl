# Rosetta Code: Sort an outline at every level - https://rosettacode.org/wiki/Sort_an_outline_at_every_level
# Based on the Rosetta Code Julia solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
import Base.print

abstract type Entry end

mutable struct OutlineEntry <: Entry
    level::Int
    text::String
    parent::Union{Entry, Nothing}
    children::Vector{Entry}
end

mutable struct Outline
    root::OutlineEntry
    entries::Vector{OutlineEntry}
    baseindent::String
end

rootentry() = OutlineEntry(0, "", nothing, [])
indentchar(ch) = ch == ' ' || ch == '\t'
firsttext(s) = something(findfirst(!indentchar, s), length(s) + 1)
# an all-blank (or empty) line gives (line, " ") as in the shared test program
splitline(s) = begin i = firsttext(s); i > length(s) ? (s, " ") : i == 1 ? ("", s) : (s[1:i-1], s[i:end]) end

const _indents = ["        "]

function Base.print(io::IO, oe::OutlineEntry)
    println(io, _indents[end]^oe.level, oe.text)
    for child in oe.children
        print(io, child)
    end
end

function Base.print(io::IO, o::Outline)
    push!(_indents, o.baseindent)
    print(io, o.root)
    pop!(_indents)
end

function firstindent(lines, default = "    ")
    for lin in lines
        s1, s2 = splitline(lin)
        s1 != "" && return s1
    end
    return default
end

function Outline(str::String)
    arr, lines = OutlineEntry[], split(str, "\n")
    root, indent, parentindex, lastindents = rootentry(), firstindent(lines), 0, 0
    if ' ' in indent && '\t' in indent
        throw("Mixed tabs and spaces are not allowed")
    end
    indentlen, indentregex = length(indent), Regex(indent)
    for (i, lin) in enumerate(lines)
        header, txt = splitline(lin)
        indentcount = length(collect(eachmatch(indentregex, header)))
        (indentcount * indentlen < length(header)) &&
            throw("Invalid indentation on line " * string(i - 1))
        if indentcount > lastindents
            parentindex = i - 1
        elseif indentcount < lastindents
            parentindex = something(findlast(x -> x.level == indentcount, arr), 0)
        end
        lastindents = indentcount
        ent = OutlineEntry(indentcount + 1, txt, parentindex == 0 ? root : arr[parentindex], [])
        push!(ent.parent.children, ent)
        push!(arr, ent)
    end
    return Outline(root, arr, indent)
end

function sorttree!(ent::OutlineEntry, rev=false, level=0)
    for child in ent.children
        sorttree!(child, rev)
    end
    if level == 0 || level == ent.level
        sort!(ent.children, lt=(x, y) -> x.text < y.text, rev=rev)
    end
    return ent
end

outlinesort!(ol::Outline, rev=false, lev=0) = begin sorttree!(ol.root, rev, lev); ol end

const outline4s = Outline("\nzeta\n    beta\n    gamma\n        lambda\n        kappa\n        mu\n    delta\nalpha\n    theta\n    iota\n    epsilon")

const outlinet1 = Outline("\nzeta\n\tgamma\n\t\tmu\n\t\tlambda\n\t\tkappa\n\tdelta\n\tbeta\nalpha\n\ttheta\n\tiota\n\tepsilon")

println("Given the text containing spaces: ", outline4s)
println("The ascending sorted text is: ", outlinesort!(outline4s))
println("The descending sorted text is: ", outlinesort!(outline4s, true))

println("Given the text containing tabs: ", outlinet1)
println("The ascending sorted text is: ", outlinesort!(outlinet1))
println("The descending sorted text is: ", outlinesort!(outlinet1, true))

try
    println("Trying to parse the first bad outline:")
    outlinebad1 = Outline("\nalpha\n    epsilon\n\tiota\n    theta\nzeta\n    beta\n    delta\n    gamma\n    \tkappa\n        lambda\n        mu")
catch y
    println("Error: ", y)
end

try
    println("Trying to parse the second bad outline:")
    outlinebad2 = Outline("\nzeta\n    beta\n   gamma\n        lambda\n         kappa\n        mu\n    delta\nalpha\n    theta\n    iota\n    epsilon")
catch y
    println("Error: ", y)
end
