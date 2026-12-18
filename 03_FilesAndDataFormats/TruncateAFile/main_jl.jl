# Rosetta Code: Truncate a file - https://rosettacode.org/wiki/Truncate_a_file
# Based on the Rosetta Code Julia solution (GFDL 1.3), adapted to the shared test data (its function header had a stray colon). See ATTRIBUTION.md.
function truncate_file(fname, size)
    if !isfile(fname)
        println("File not found")
        return
    end
    if size >= filesize(fname)
        println("Requested file size isn't less than existing size")
        return
    end
    open(fname, "r+") do f
        truncate(f, size)
    end
    println("Truncated test.txt to $size bytes")
end

# retries removal (Windows can briefly hold a deleted file)
function remove_work()
    for _ in 1:50
        try
            rm("work_jl"; recursive=true, force=true)
        catch
        end
        isdir("work_jl") || return
        sleep(0.02)
    end
    rm("work_jl"; recursive=true, force=true)
end

remove_work()
mkpath("work_jl")
path = "work_jl/test.txt"
cp("rsc/test.txt", path)
println("before: test.txt has $(filesize(path)) bytes")
truncate_file(path, 10)
println("after: test.txt has $(filesize(path)) bytes: $(read(path, String))")
truncate_file(path, 10)
truncate_file("work_jl/missing.txt", 5)
remove_work()
