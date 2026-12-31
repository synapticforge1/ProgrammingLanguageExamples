# Rosetta Code: Find the intersection of a line with a plane - https://rosettacode.org/wiki/Find_the_intersection_of_a_line_with_a_plane
# Based on the Rosetta Code Julia solution (GFDL 1.3), adapted to the shared test data and output text. See ATTRIBUTION.md.
using LinearAlgebra

function lineplanecollision(planenorm::Vector, planepnt::Vector, raydir::Vector, raypnt::Vector)
    ndotu = dot(planenorm, raydir)
    if ndotu ≈ 0 error("no intersection or line is within plane") end

    w  = raypnt - planepnt
    si = -dot(planenorm, w) / ndotu
    ψ  = w .+ si .* raydir .+ planepnt
    return ψ
end

function testcollision()
    # Define plane
    planenorm = Float64[0, 0, 1]
    planepnt  = Float64[0, 0, 5]

    # Define ray
    raydir = Float64[0, -1, -1]
    raypnt = Float64[0,  0, 10]

    ψ = lineplanecollision(planenorm, planepnt, raydir, raypnt)
    println("intersection at $ψ")
end

testcollision()
