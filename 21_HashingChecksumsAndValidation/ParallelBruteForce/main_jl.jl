# Rosetta Code: Parallel brute force - https://rosettacode.org/wiki/Parallel_brute_force
# Based on the Rosetta Code Julia solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
# The RC version used the Distributed @everywhere/pmap API (Sys.CPU_CORES and hex2bytes are gone from current Julia).
# This one splits the 26^5 serial numbers across Threads.@threads tasks (start julia with -t auto for all cores).
using SHA

const HASHES = ["1115dd800feaacefdf481f1f9070374a2a81e27880f187396db67958b207cbad",
                "3a7bd3e2360a3d29eea436fcfb7e44c735d117c42d1c1835420b6b9942dd4f1b",
                "74e1bb62f8dabb8125a58852b63bdf6eaef667cb56ac7f7cdba6d7305c50a22f"]
const TARGETS = map(hex2bytes, HASHES)

function bruteForceRange(startSerial, numberToDo, found)
    password = zeros(UInt8, 5)
    for count in 1:numberToDo
        n = startSerial + count - 1
        for pos in 5:-1:1               # base-26 digits, last letter varies fastest
            password[pos] = UInt8(97 + n % 26)
            n = n ÷ 26
        end
        hashbytes = sha256(password)
        t = findfirst(==(hashbytes), TARGETS)
        if t !== nothing
            found[t] = String(copy(password))   # one slot per hash, written by one task only
        end
    end
end

function main()
    found = fill("", length(HASHES))
    total = 26^5
    chunks = 26                         # one chunk per first letter
    perChunk = total ÷ chunks
    Threads.@threads for c in 0:chunks-1
        bruteForceRange(c * perChunk, perChunk, found)
    end
    # Print in the task's hash order, not in the order the threads finish.
    for (i, h) in enumerate(HASHES)
        isempty(found[i]) || println("$(found[i]) => $h")
    end
end

main()
