# Rosetta Code: Voronoi diagram - https://rosettacode.org/wiki/Voronoi_diagram
# Transliterated from main_py.py (the Rosetta Code Julia solution draws its own anti-aliased image with floating-point distances and its own random numbers, so it cannot give the shared PPM). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Shared data (D29, D84): sites and colours from the minstd generator (state starts at 1, state = state * 48271 mod 2147483647, each value = state mod range, drawn as x, y, r, g, b per site); nearest site by squared integer distance, ties to the lowest index; writes the 60x60 image as the plain-text PPM voronoi.ppm.
const W, H, N = 60, 60, 12
state = 1
function next_value(limit)
    global state
    state = state * 48271 % 2147483647
    return state % limit
end

nx = Int[]; ny = Int[]; nr = Int[]; ng = Int[]; nb = Int[]
for _ in 1:N
    push!(nx, next_value(W))
    push!(ny, next_value(H))
    push!(nr, next_value(256))
    push!(ng, next_value(256))
    push!(nb, next_value(256))
end

lines = ["P3", "$W $H", "255"]
for y in 0:H-1
    row = String[]
    for x in 0:W-1
        dmin = (nx[1] - x)^2 + (ny[1] - y)^2
        j = 1
        for i in 2:N
            d = (nx[i] - x)^2 + (ny[i] - y)^2
            if d < dmin
                dmin = d
                j = i
            end
        end
        push!(row, "$(nr[j]) $(ng[j]) $(nb[j])")
    end
    push!(lines, join(row, " "))
end
write("voronoi.ppm", join(lines, "\n") * "\n")
println("Wrote voronoi.ppm with $N sites")
