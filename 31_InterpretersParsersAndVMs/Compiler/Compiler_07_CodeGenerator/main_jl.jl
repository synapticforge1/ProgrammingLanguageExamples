# Rosetta Code: Compiler/code generator - https://rosettacode.org/wiki/Compiler/code_generator
# Based on the Rosetta Code Julia solution (GFDL 1.3), adapted to read rsc/input.txt or ARGS[1] and to print the listing like the other languages (the show method); the Or and Negate names in ops32 are fixed, the debug exit on long assignments is removed, If reads its two-branch node and no longer duplicates code, and labels are kept as nop entries so nested jump targets cannot be lost. See ATTRIBUTION.md.
import Base.show

mutable struct Asm32
    offset::Int32
    code::String
    arg::Int32
    targ::Int32
end
Asm32(code, arg = 0) = Asm32(0, code, arg, 0)

function show(io::IO, a::Asm32)
    print(io, lpad("$(a.offset)", 4), " ")
    if a.code in ["store", "fetch"]
        print(io, a.code, " [$(a.arg)]")
    elseif a.code == "push"
        print(io, "push  $(a.arg)")
    elseif a.code == "jz"
        print(io, "jz     ($(a.arg)) $(a.targ)")
    elseif a.code == "jmp"
        print(io, "jmp    ($(a.arg)) $(a.targ)")
    else
        print(io, a.code)
    end
end

const ops32 = Dict{String,String}("Multiply" => "mul", "Divide" => "div", "Mod" => "mod", "Add" => "add",
    "Subtract" => "sub", "Less" => "lt", "Greater" => "gt", "LessEqual" => "le", "GreaterEqual" => "ge",
    "Equal" => "eq", "NotEqual" => "ne", "And" => "and", "Or" => "or", "Not" => "not", "Negate" => "neg",
    "Prtc" => "prtc", "Prti" => "prti", "Prts" => "prts")

function compiletoasm(io)
    identifiers = Vector{String}()
    strings = Vector{String}()
    labels = Vector{Int}()

    function cpile(io, islefthandside = false)
        arr = Vector{Asm32}()
        jlabel() = (push!(labels, length(labels) + 1); labels[end])
        m = match(r"^(\w+|;)\s*([\d\w\"\\ \S]+)?", strip(readline(io)))
        x, val = m == nothing ? Pair(";", 0) : m.captures
        if x == ";" return arr
        elseif x == "Assign"
            lhs = cpile(io, true)
            rhs = cpile(io)
            append!(arr, rhs)
            append!(arr, lhs)
        elseif x == "Integer" push!(arr, Asm32("push", parse(Int32, val)))
        elseif x == "String"
            if !(val in strings)
                push!(strings, val)
            end
            push!(arr, Asm32("push", findfirst(x -> x == val, strings) - 1))
        elseif x == "Identifier"
            if !(val in identifiers)
                if !islefthandside
                    throw("Identifier $val referenced before it is assigned")
                end
                push!(identifiers, val)
            end
            push!(arr, Asm32(islefthandside ? "store" : "fetch", findfirst(x -> x == val, identifiers) - 1))
        elseif haskey(ops32, x)
            append!(arr, cpile(io))
            append!(arr, cpile(io))
            push!(arr, Asm32(ops32[x]))
        elseif x ==  "If"
            append!(arr, cpile(io))
            x, y = jlabel(), jlabel()
            push!(arr, Asm32("jz", x))
            readline(io) # the If node that holds the two branches
            append!(arr, cpile(io))
            els = cpile(io)
            if length(els) > 0
                push!(arr, Asm32("jmp", y), Asm32(x, "nop", 0, 0))
                append!(arr, els)
                push!(arr, Asm32(y, "nop", 0, 0))
            else
                push!(arr, Asm32(x, "nop", 0, 0))
            end
        elseif x == "While"
            x, y = jlabel(), jlabel()
            push!(arr, Asm32(x, "nop", 0, 0))
            append!(arr, cpile(io))
            push!(arr, Asm32("jz", y))
            append!(arr, cpile(io))
            push!(arr, Asm32("jmp", x), Asm32(y, "nop", 0, 0))
        elseif x == "Sequence"
            append!(arr, cpile(io))
            append!(arr, cpile(io))
        else
            throw("unknown node type: $x")
        end
        arr
    end

    # compile AST
    asmarr = cpile(io)
    push!(asmarr, Asm32("halt"))
    # renumber offset column with actual offsets
    pos = 0
    jmps = Dict{Int, Int}()
    for acode in asmarr
        if acode.code == "nop"
            jmps[acode.offset] = pos # a label: the next instruction's address
        else
            acode.offset = pos
            pos += acode.code in ["push", "store", "fetch", "jz", "jmp"] ? 5 : 1
        end
    end
    filter!(x -> x.code != "nop", asmarr)
    # fix up jump destinations
    for acode in asmarr
        if acode.code in ["jz", "jmp"]
            if haskey(jmps, acode.arg)
                acode.targ = jmps[acode.arg]
                acode.arg = acode.targ - acode.offset -1
            else
                throw("unknown jump location: $acode")
            end
        end
    end
    # print Datasize and Strings header
    println("Datasize: $(length(identifiers)) Strings: $(length(strings))\n" *
        join(strings, "\n") )
    # print assembly lines
    foreach(println, asmarr)
end

open(length(ARGS) > 0 ? ARGS[1] : "rsc/input.txt") do io
    compiletoasm(io)
end
