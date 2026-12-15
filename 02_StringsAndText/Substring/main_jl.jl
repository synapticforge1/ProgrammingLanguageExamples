# Rosetta Code: Substring - https://rosettacode.org/wiki/Substring
# Adapted from the Rosetta Code Julia solution (GFDL 1.3), updated for current Julia (search was replaced by findfirst). See ATTRIBUTION.md.
# Julia indexes from 1, so n = 2 starts at the second character.
s = "abcdefgh"
n = 2
m = 3
println(s[n:n+m-1])
println(s[n:end])
println(s[1:end-1])
i = findfirst('d', s)
println(s[i:i+m-1])
i = first(findfirst("cd", s))
println(s[i:i+m-1])
