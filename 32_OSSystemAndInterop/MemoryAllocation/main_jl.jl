# Rosetta Code: Memory allocation - https://rosettacode.org/wiki/Memory_allocation
# Based on the Rosetta Code Julia solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
# Garbage collected: allocation is creating the array, and releasing is dropping the reference (the collector reclaims it later).
ints = Vector{Int32}(undef, 10)
for i in 0:9
    ints[i+1] = i * i
end
println("heap: 10 ints filled with i*i, sum = ", sum(ints))

push!(ints, 100)  # the buffer grows
println("heap: grown to ", length(ints), " ints, last = ", ints[11], ", sum = ", sum(ints))

zeroed = zeros(Int32, 10)
println("heap: zeroed 10 ints, sum = ", sum(zeroed))

onstack = ntuple(i -> Int32((i - 1) * 3), 10)  # an immutable tuple: no heap allocation needed
println("stack: 10 ints filled with i*3, sum = ", sum(onstack))

ints = nothing
zeroed = nothing  # drop the references
println("released")
