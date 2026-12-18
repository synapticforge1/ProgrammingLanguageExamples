# Rosetta Code: Create a file - https://rosettacode.org/wiki/Create_a_file
# Based on the Rosetta Code Julia solution (GFDL 1.3), adapted to work in work_jl/ and skip the root (D82); removal retries (Windows can briefly hold a deleted file). See ATTRIBUTION.md.
# many I/O functions have UNIX names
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
end

remove_work()
mkpath("work_jl")

mkdir("work_jl/docs")
println("docs successfully created")
touch("work_jl/output.txt")
println("output.txt successfully created")

# the root needs administrator rights, so it is skipped
println("Filesystem root skipped (D82): creating files there needs administrator rights")
remove_work()
