# Rosetta Code: Intersecting number wheels - https://rosettacode.org/wiki/Intersecting_number_wheels
# Based on the Rosetta Code Julia solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
const d1 = Dict("A" => [["1", "2", "3"], 1])
const d2 = Dict("A" => [["1", "B", "2"], 1], "B" => [["3", "4"], 1])
const d3 = Dict("A" => [["1", "D", "D"], 1], "D" => [["6", "7", "8"], 1])
const d4 = Dict("A" => [["1", "B", "C"], 1], "B" => [["3", "4"], 1],
    "C" => [["5", "B"], 1])

function getvalue!(wheelname, allwheels)
    wheel = allwheels[wheelname]
    s = wheel[1][wheel[2]]
    wheel[2] = mod1(wheel[2] + 1, length(wheel[1]))
    return haskey(allwheels, s) ? getvalue!(s, allwheels) : s
end

function testwheels(group, wheels, numterms = 20, firstwheel = "A")
    println("Intersecting Number Wheel group:\n  ", group)
    print("  Generates:\n    ")
    for _ in 1:numterms
        print(getvalue!(firstwheel, wheels), " ")
    end
    println("...\n")
end

testwheels("A: 1 2 3", d1)
testwheels("A: 1 B 2; B: 3 4", d2)
testwheels("A: 1 D D; D: 6 7 8", d3)
testwheels("A: 1 B C; B: 3 4; C: 5 B", d4)
