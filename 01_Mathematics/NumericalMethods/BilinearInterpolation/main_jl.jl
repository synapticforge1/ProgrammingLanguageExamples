# Rosetta Code: Bilinear interpolation - https://rosettacode.org/wiki/Bilinear_interpolation
# Based on the Rosetta Code Julia solution (GFDL 1.3), adapted to the shared test data: standard library only (a short itp replaces Interpolations.jl), with the sampling positions of main_py.py. See ATTRIBUTION.md.
# Shared data (D84): reads the 20x20 image rsc/test_image.ppm (plain-text PPM, made for this collection), scales it by 1.6, writes test_image_larger.ppm and prints a checksum of all output values.
# The new size, 32, is a power of two, so every interpolated value is exact in single and double precision and cutting it to an integer gives the same result everywhere.
lerp(s, e, t) = s + (e - s) * t

# Linear interpolation in both directions between the four pixels around (x, y).
function itp(A, x, y)
    xi, yi = floor(Int, x), floor(Int, y)
    xn, yn = min(xi + 1, size(A, 1)), min(yi + 1, size(A, 2))
    return lerp.(lerp.(A[xi, yi], A[xn, yi], x - xi), lerp.(A[xi, yn], A[xn, yn], x - xi), y - yi)
end

function enlarge(A::Matrix, factor::AbstractFloat)
    lx, ly = size(A)
    nx, ny = floor.(Int, factor .* (lx, ly))
    vx, vy = [1 + x / nx * (lx - 1) for x in 0:nx-1], [1 + y / ny * (ly - 1) for y in 0:ny-1]
    return [floor.(Int, itp(A, x, y)) for x in vx, y in vy]
end

# A plain-text PPM: P3, width, height, 255, then r g b per pixel. A[x, y] is one (r, g, b) pixel.
function load(path)
    v = parse.(Int, split(read(path, String))[2:end])
    return reshape([Tuple(v[i:i+2]) for i in 4:3:length(v)], v[1], v[2])
end

function save(path, A)
    rows = [join((join(p, " ") for p in A[:, y]), " ") for y in axes(A, 2)]
    write(path, "P3\n$(size(A, 1)) $(size(A, 2))\n255\n" * join(rows, "\n") * "\n")
end

checksum(A) = foldl((total, v) -> (total * 31 + v) % 1000003, Iterators.flatten(A); init = 0)

A = load("rsc/test_image.ppm")
Alarge = enlarge(A, 1.6)
save("test_image_larger.ppm", Alarge)
println("Wrote test_image_larger.ppm: $(size(Alarge, 1))x$(size(Alarge, 2)), checksum $(checksum(Alarge))")
