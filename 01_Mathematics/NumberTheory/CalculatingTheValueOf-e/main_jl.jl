# Rosetta Code: Calculating the value of e - https://rosettacode.org/wiki/Calculating_the_value_of_e
# Based on the Rosetta Code Julia solution (GFDL 1.3), adapted to the shared test data and output format (only the Float64 value is printed, with the Float64 value of ℯ, each rounded to 14 significant digits with @sprintf %.14g, D74). See ATTRIBUTION.md.
using Printf

module NeperConstant

export NeperConst

struct NeperConst{T}
    val::T
end

Base.show(io::IO, nc::NeperConst{T}) where T = print(io, "ℯ (", T, ") = ", nc.val)

function NeperConst{T}() where T
    local e::T  = 2.0
    local e2::T = 1.0
    local den::(T ≡ BigFloat ? BigInt : Int128) = 1
    local n::typeof(den) = 2
    while e ≠ e2
        e2 = e
        den *= n
        n += one(n)
        e += 1.0 / den
    end
    return NeperConst{T}(e)
end

end  # module NeperConstant


using .NeperConstant

nc = NeperConst{Float64}()
println("Computed e = ", @sprintf("%.14g", nc.val))
println("Real e = ", @sprintf("%.14g", Float64(ℯ)))
