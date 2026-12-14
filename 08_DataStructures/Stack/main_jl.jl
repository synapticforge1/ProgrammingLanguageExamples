# Rosetta Code: Stack - https://rosettacode.org/wiki/Stack
# Based on the Rosetta Code Julia solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
stack = Int[]
println("empty: ", isempty(stack))
for i in 1:3
    push!(stack, i)
    println("push ", i)
end
println("empty: ", isempty(stack))
while !isempty(stack)
    println("pop ", pop!(stack))
end
println("empty: ", isempty(stack))
