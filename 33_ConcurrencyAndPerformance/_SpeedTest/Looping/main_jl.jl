# Original benchmark from this collection (not a Rosetta Code task): Looping
# Transliterated from main_py.py.
function runner()
    # An IOBuffer avoids repeated concatenation.
    io = IOBuffer()
    for i in 1:1_000_000
        print(io, i, ' ')
    end
    return String(take!(io))
end

start = time_ns()
output = runner()
elapsed = time_ns() - start

# The string itself is not printed (about 6.9 MB); a summary read back from it is.
println("Built a string of $(count(==(' '), output)) numbers: $(length(output)) characters")
println("Last number: $(last(split(output)))")

println(stderr, "$(elapsed / 1e6) milli-s")
