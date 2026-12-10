# Rosetta Code: Water collected between towers - https://rosettacode.org/wiki/Water_collected_between_towers
# Based on the Rosetta Code Julia solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
function watercollected(towers::Vector{Int})
    high_lft = vcat(0, accumulate(max, towers[1:end-1]))
    high_rgt = vcat(reverse(accumulate(max, towers[end:-1:2])), 0)
    waterlvl = max.(min.(high_lft, high_rgt) .- towers, 0)
    return high_lft, high_rgt, waterlvl
end

function towerprint(towers)
    high_lft, high_rgt, waterlvl = watercollected(towers)
    println("highest_left:   ", high_lft)
    println("highest_right:  ", high_rgt)
    println("water_level:    ", waterlvl)
    println("tower_level:    ", towers)
    println("total_water:    ", sum(waterlvl))
    println()
end

for towers in [[1, 5, 3, 7, 2], [5, 3, 7, 2, 6, 4, 5, 9, 1, 2],
    [2, 6, 3, 5, 2, 8, 1, 4, 2, 2, 5, 3, 5, 7, 4, 1],
    [5, 5, 5, 5], [5, 6, 7, 8], [8, 7, 7, 6], [6, 7, 10, 7, 6]]
    towerprint(towers)
end
