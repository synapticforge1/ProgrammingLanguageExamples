# Rosetta Code: Constrained random points on a circle - https://rosettacode.org/wiki/Constrained_random_points_on_a_circle
# Transliterated from main_py.py (the Rosetta Code Julia solution draws to a window or uses its own random numbers, so it cannot give the shared PPM). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Shared data (D29, D84): points from the minstd generator (state starts at 1, state = state * 48271 mod 2147483647, index = state mod 404); writes the 31x31 grid as the plain-text PPM circle.ppm.
points = Tuple{Int,Int}[]
for y in -15:15
    for x in -15:15
        r2 = x * x + y * y
        if 100 <= r2 <= 225
            push!(points, (x, y))
        end
    end
end

grid = zeros(Int, 31, 31)
state = 1
for _ in 1:100
    global state = state * 48271 % 2147483647
    x, y = points[state % length(points) + 1]
    grid[y + 16, x + 16] = 1
end

open("circle.ppm", "w") do f
    write(f, "P3\n31 31\n255\n")
    for r in 1:31
        write(f, join([grid[r, c] == 1 ? "255 0 255" : "0 0 0" for c in 1:31], " "), "\n")
    end
end
println("Wrote circle.ppm with ", sum(grid), " distinct points")
