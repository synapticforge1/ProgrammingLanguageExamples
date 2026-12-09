# Rosetta Code: Topological sort - https://rosettacode.org/wiki/Topological_sort
# Based on the Rosetta Code Julia solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
# Returns the compile order as a vector of levels (each level sorted alphabetically).
function toposort(data::Dict{T,Set{T}}) where T
    data = copy(data)
    for (k, v) in data
        delete!(v, k)
    end
    extraitems = setdiff(reduce(∪, values(data)), keys(data))
    for item in extraitems
        data[item] = Set{T}()
    end
    rst = Vector{Vector{T}}()
    while true
        ordered = Set(item for (item, dep) in data if isempty(dep))
        if isempty(ordered) break end
        push!(rst, sort(collect(ordered)))
        data = Dict{T,Set{T}}(item => setdiff(dep, ordered) for (item, dep) in data if item ∉ ordered)
    end
    @assert isempty(data) "a cyclic dependency exists amongst $(keys(data))"
    return rst
end

function makedata(dw01_extra)
    Dict{String,Set{String}}(
        "des_system_lib" => Set(split("std synopsys std_cell_lib des_system_lib dw02 dw01 ramlib ieee")),
        "dw01" =>           Set(split("ieee dw01 dware gtech " * dw01_extra)),
        "dw02" =>           Set(split("ieee dw02 dware")),
        "dw03" =>           Set(split("std synopsys dware dw03 dw02 dw01 ieee gtech")),
        "dw04" =>           Set(split("dw04 ieee dw01 dware gtech")),
        "dw05" =>           Set(split("dw05 ieee dware")),
        "dw06" =>           Set(split("dw06 ieee dware")),
        "dw07" =>           Set(split("ieee dware")),
        "dware" =>          Set(split("ieee dware")),
        "gtech" =>          Set(split("ieee gtech")),
        "ramlib" =>         Set(split("std ieee")),
        "std_cell_lib" =>   Set(split("ieee std_cell_lib")),
        "synopsys" =>       Set{SubString{String}}(),
        )
end

println("Compile order, one dependency level per line:")
for (i, level) in enumerate(toposort(makedata("")))
    println(i, ": ", join(level, " "))
end
println("\nWith dw04 added to the dependencies of dw01:")
try
    toposort(makedata("dw04"))
    println("orderable")
catch
    println("unorderable: dependency cycle detected")
end
