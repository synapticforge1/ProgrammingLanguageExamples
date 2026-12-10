# Rosetta Code: Validate International Securities Identification Number - https://rosettacode.org/wiki/Validate_International_Securities_Identification_Number
# Based on the Rosetta Code Julia solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
luhntest(x::Integer) = (sum(digits(x)[1:2:end]) + sum(map(x -> sum(digits(x)), 2 * digits(x)[2:2:end]))) % 10 == 0
luhntest(x::AbstractString) = luhntest(parse(Int, x))

function checkISIN(inum::AbstractString)
    length(inum) == 12 && all(isletter, inum[1:2]) || return false
    return parse.(Int, collect(inum), base = 36) |> join |> luhntest
end

tests = ["US0378331005", "US0373831005", "U50378331005",
    "US03378331005", "AU0000XVGZA3", "AU0000VXGZA3", "FR0000988040"]
println("[", join([checkISIN(inum) ? "True" : "False" for inum in tests], ", "), "]")
