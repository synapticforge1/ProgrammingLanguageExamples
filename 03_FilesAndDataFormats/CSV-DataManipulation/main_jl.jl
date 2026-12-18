# Rosetta Code: CSV data manipulation - https://rosettacode.org/wiki/CSV_data_manipulation
# Adapted from the Rosetta Code Julia solution (GFDL 1.3), updated to the standard library (DelimitedFiles instead of the DataFrames and CSV packages), working in work_jl/ on a copy of rsc/data.csv (D82); removal retries (Windows can briefly hold a deleted file). See ATTRIBUTION.md.
using DelimitedFiles

# Windows can briefly hold a deleted file, so removal retries.
function remove_work()
    for _ in 1:50
        try
            rm("work_jl"; force=true, recursive=true)
        catch
        end
        isdir("work_jl") || return
        sleep(0.02)
    end
    rm("work_jl"; force=true, recursive=true)
end

remove_work()
mkpath("work_jl")
cp("rsc/data.csv", "work_jl/csv_data_manipulation_in.dat")

ifn = "work_jl/csv_data_manipulation_in.dat"
ofn = "work_jl/csv_data_manipulation_out.dat"

data, header = readdlm(ifn, ',', Int; header=true)
sums = sum(data; dims=2)
open(ofn, "w") do io
    println(io, join(vec(header), ","), ",SUM")
    writedlm(io, hcat(data, sums), ',')
end

print(read(ofn, String))
remove_work()
