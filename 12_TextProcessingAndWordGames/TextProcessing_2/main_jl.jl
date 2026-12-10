# Rosetta Code: Text processing/2 - https://rosettacode.org/wiki/Text_processing/2
# Written for this collection from the Rosetta Code task description and the Kotlin/Python solutions (the Rosetta Code Julia
# solution needs DataFrames and prints a table). Task text: GFDL 1.3. See ATTRIBUTION.md.
using Printf

function main()
    path = "rsc/readings.txt"
    count = 0
    invalid = 0
    all_good = 0
    dates = String[]            # first-seen order
    seen = Dict{String,Int}()
    for line in eachline(path)
        count += 1
        fields = split(strip(line))
        if length(fields) == 49
            d = String(fields[1])
            if haskey(seen, d)
                seen[d] += 1
            else
                seen[d] = 1
                push!(dates, d)
            end
            good = 0
            for i in 3:2:49
                if parse(Int, fields[i]) >= 1
                    good += 1
                end
            end
            good == 24 && (all_good += 1)
        else
            invalid += 1
        end
    end
    println("File = ", path)
    println("\nDuplicated dates:")
    for d in dates
        seen[d] > 1 && println("  ", d, " (", seen[d], " times)")
    end
    println("\nTotal number of records   : ", count)
    @printf("Number of invalid records : %d (%.2f%%)\n", invalid, invalid / count * 100.0)
    @printf("Number which are all good : %d (%.2f%%)\n", all_good, all_good / count * 100.0)
end

main()
