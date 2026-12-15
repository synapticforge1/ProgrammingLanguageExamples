# Rosetta Code: String matching - https://rosettacode.org/wiki/String_matching
# Based on the Rosetta Code Julia solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
tf(b) = b ? "True" : "False"

s1 = "abracadabra"
s2 = "abra"
println(s1, " begins with ", s2, ": ", tf(startswith(s1, s2)))
println(s1, " ends with ", s2, ": ", tf(endswith(s1, s2)))
if occursin(s2, s1)
    # eachmatch gives 1-based offsets; overlap=true tests every position
    indices = [m.offset - 1 for m in eachmatch(Regex(s2), s1, overlap=true)]
    println(s1, " contains ", s2, " at these indices: ", join(indices, ", "))
else
    println(s1, " does not contain ", s2, ".")
end
