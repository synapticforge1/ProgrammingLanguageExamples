# Rosetta Code: Convert seconds to compound duration - https://rosettacode.org/wiki/Convert_seconds_to_compound_duration
# Based on the Rosetta Code Julia solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
# 1.x
function duration(sec::Integer)::String
    t = Array{Int}([])
    for dm in (60, 60, 24, 7)
        sec, m = divrem(sec, dm)
        pushfirst!(t, m)
    end
    pushfirst!(t, sec)
    return join(["$num $unit" for (num, unit) in zip(t, ["wk", "d", "hr", "min", "sec"]) if num > 0], ", ")
end

for sec in (7259, 86400, 6000000)
    println(lpad(sec, 7), " sec = ", duration(sec))
end
