# Rosetta Code: Vector - https://rosettacode.org/wiki/Vector
# Based on the Rosetta Code Julia solution (GFDL 1.3), adapted to the shared test data and output format (the output of main_py.py, each value rounded to 14 significant digits with @sprintf %.14g, D74). See ATTRIBUTION.md.
module SpatialVectors

export SpatialVector

using LinearAlgebra
using Printf

struct SpatialVector{N,T}
    coord::NTuple{N,T}
end

SpatialVector(s::NTuple{N,T}, e::NTuple{N,T}) where {N,T} =
    SpatialVector{N,T}(e .- s)
# the vector of the given slope and length, as main_py.py builds it
function SpatialVector(∠::T, val::T) where T
    θ = atan(∠)
    x = val * sin(θ)
    y = val * cos(θ)
    return SpatialVector((x, y))
end

angularcoef(v::SpatialVector{2,T}) where T = v.coord[2] / v.coord[1]
LinearAlgebra.norm(v::SpatialVector) = LinearAlgebra.norm(v.coord)

# %.14g, plus ".0" on a whole number (Python's repr)
function fmt(x)
    s = @sprintf("%.14g", x)
    return occursin('.', s) || occursin('e', s) ? s : s * ".0"
end

function Base.show(io::IO, v::SpatialVector{2,T}) where T
    print(io, "Vector(slope=", fmt(angularcoef(v)), ", length=", fmt(norm(v)), ")")
end

Base.:-(v::SpatialVector) = SpatialVector(.-v.coord)

Base.:+(a::SpatialVector{N,T}, b::SpatialVector{N,U}) where {N,T,U} =
    SpatialVector{N,promote_type(T, U)}(a.coord .+ b.coord)
Base.:-(a::SpatialVector{N,T}, b::SpatialVector{N,U}) where {N,T,U} =
    SpatialVector{N,promote_type(T, U)}(a.coord .- b.coord)
Base.:*(a::SpatialVector{N,T}, b::SpatialVector{N,U}) where {N,T,U} =
    SpatialVector{N,promote_type(T, U)}(a.coord .* b.coord)
Base.:*(v::SpatialVector, n::Number) = SpatialVector(n .* v.coord)
Base.:*(n::Number, v::SpatialVector) = v * n

Base.:/(n::T, v::SpatialVector{N,U}) where {N,T,U} =
        SpatialVector{N,promote_type(T, float(U))}(broadcast(/, n, v.coord))
Base.:/(v::SpatialVector, n::Number) = SpatialVector(v.coord ./ n)


end  # module SpatialVectors


using .SpatialVectors

v1 = SpatialVector(1.0, 1.0)

println("Pretty print:")
println(v1)
println()
println("Addition:")
v2 = v1 + v1
println(v2)
println()
println("Subtraction:")
println(v2 - v1)
println()
println("Multiplication:")
println(v1 * 2)
println()
println("Division:")
println(v2 / 2)
