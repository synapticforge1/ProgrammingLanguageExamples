# Rosetta Code: Determine if two triangles overlap - https://rosettacode.org/wiki/Determine_if_two_triangles_overlap
# Based on the Rosetta Code Julia solution (GFDL 1.3), adapted to the shared test data and output format (the eight cases of main_py.py, each printed as "True True": result, then the expected result). See ATTRIBUTION.md.
module Triangles

using LinearAlgebra

export AntiClockwise, Both, StrictCheck, MildCheck

abstract type Widing end
struct AntiClockwise <: Widing end
struct Both          <: Widing end

function _check_triangle_winding(t, widing::AntiClockwise)
    trisq = fill!(Matrix{eltype(t)}(undef, 3, 3), 1)
    trisq[:, 1:2] .= t
    det(trisq) < 0 && throw(ArgumentError("triangle has wrong winding direction"))
    return trisq
end

function _check_triangle_winding(t, widing::Both)
    trisq = fill!(Matrix{eltype(t)}(undef, 3, 3), 1)
    trisq[:, 1:2] .= t
    if det(trisq) < 0
        tmp = trisq[2, :]
        trisq[2, :] .= trisq[1, :]
        trisq[1, :] .= tmp
    end
    return trisq
end

abstract type OnBoundaryCheck end
struct StrictCheck <: OnBoundaryCheck end
struct MildCheck   <: OnBoundaryCheck end

_checkedge(::StrictCheck, x, ϵ) = det(x) < ϵ
_checkedge(::MildCheck, x, ϵ)   = det(x) ≤ ϵ

function overlap(T₁, T₂, onboundary::OnBoundaryCheck=MildCheck(),; ϵ=0.0, widing::Widing=AntiClockwise())
    # Trangles must be expressed anti-clockwise
    T₁ = _check_triangle_winding(T₁, widing)
    T₂ = _check_triangle_winding(T₂, widing)

    edge = similar(T₁)
    for (A, B) in ((T₁, T₂), (T₂, T₁)), i in 1:3
        circshift!(edge, A, (i, 0))
        @views if all(_checkedge(onboundary, vcat(edge[1:2, :], B[r, :]'), ϵ) for r in 1:3)
            return false
        end
    end

    return true
end

end  # module Triangles

using .Triangles

show_result(got, expected) = println(got ? "True" : "False", " ", expected ? "True" : "False")

t1 = [0 0; 5 0; 0 5]
t2 = [0 0; 5 0; 0 6]
show_result(Triangles.overlap(t1, t2), true)

t1 = [0 0; 0 5; 5 0]
t2 = [0 0; 0 6; 5 0]
show_result(Triangles.overlap(t1, t2, widing=Both()), true)

t1 = [0 0; 5 0; 0 5]
t2 = [-10 0; -5 0; -1 6]
show_result(Triangles.overlap(t1, t2), false)

t1 = [0 0; 5 0; 2.5 5]
t2 = [0 4; 2.5 -1; 5 4]
show_result(Triangles.overlap(t1, t2), true)

t1 = [0 0; 1 1; 0 2]
t2 = [2 1; 3 0; 3 2]
show_result(Triangles.overlap(t1, t2), false)

t1 = [0 0; 1 1; 0 2]
t2 = [2 1; 3 -2; 3 4]
show_result(Triangles.overlap(t1, t2), false)

# Barely touching
t1 = [0 0; 1 0; 0 1]
t2 = [1 0; 2 0; 1 1]
show_result(Triangles.overlap(t1, t2, StrictCheck()), true)

# Barely touching
t1 = [0 0; 1 0; 0 1]
t2 = [1 0; 2 0; 1 1]
show_result(Triangles.overlap(t1, t2, MildCheck()), false)
