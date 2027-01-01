# Rosetta Code: Read a configuration file - https://rosettacode.org/wiki/Read_a_configuration_file
# Based on the Rosetta Code Julia solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
# Changed from the RC code: the file is rsc/rosetta.conf and the values print like main_py.py.
# Changed (D99): the values stay in the Dict. The RC code also made a global variable of each name with eval, so the file could replace any variable of the program.
function readconf(file)
    vars = Dict()
    for line in eachline(file)
        line = strip(line)
        if !isempty(line) && !startswith(line, '#') && !startswith(line, ';')
            fspace  = findfirst(isequal(' '), line)
            if isnothing(fspace)
                vars[Symbol(lowercase(line))] = true
            else
                vname, line = Symbol(lowercase(line[1:fspace-1])), line[fspace+1:end]
                value = ',' ∈ line ? strip.(split(line, ',')) : line
                vars[vname] = value
            end
        end
    end
    return vars
end

vars = readconf("rsc/rosetta.conf")

for (title, name) in [("Needs Peeling", :needspeeling), ("Full Name", :fullname), ("Favorite Fruit", :favouritefruit),
                      ("Seeds Removed", :seedsremoved), ("Other Family", :otherfamily)]
    value = vars[name]
    println(title, ":")
    println(value isa AbstractVector ? "[" * join(["'" * v * "'" for v in value], ", ") * "]" : value)
    println()
end
