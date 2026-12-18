# Rosetta Code: Rename a file - https://rosettacode.org/wiki/Rename_a_file
# Based on the Rosetta Code Julia solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
# Changed (D82): works in a fresh work_jl/ copy of docs/ (removed at the end) so the folder stays unchanged, and skips the filesystem root (needs administrator rights). Windows can briefly lock a just-written directory, so its rename is retried. Removal of the work folder is retried too (Windows can briefly hold a deleted file).
# Remove the work folder, retrying while it is still there (Windows can briefly hold a deleted file).
function remove_work()
    for attempt in 1:50
        try
            rm("work_jl", recursive=true, force=true)
        catch
        end
        isdir("work_jl") || return
        sleep(0.02)
    end
    error("cannot remove work_jl")
end

remove_work()
mkpath("work_jl/docs")
cp("docs/input.txt", "work_jl/docs/input.txt")

mv("work_jl/docs/input.txt", "work_jl/docs/output.txt")
println("Renamed docs/input.txt to docs/output.txt")
for attempt in 1:100
    try
        mv("work_jl/docs", "work_jl/mydocs")
        break
    catch e
        attempt == 100 && rethrow()
        sleep(0.02)
    end
end
println("Renamed docs to mydocs")
println("mydocs/output.txt exists: ", isfile("work_jl/mydocs/output.txt"))
remove_work()
println("Filesystem root: skipped (needs administrator rights)")
