# Rosetta Code: Remove lines from a file - https://rosettacode.org/wiki/Remove_lines_from_a_file
# Based on the Rosetta Code Julia solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
# The RC script (line numbers on the command line, old Julia: Uint, Base.source_path, readlines keeping newlines) became remove_lines(file, start, count): numbers = start:start+count-1, parse(Uint) is gone and readlines needs keep=true. Main copies rsc/input_original.txt into a fresh work_jl/ folder (D82), prints, removes 3 lines from line 2, prints again and cleans up (retries removal: Windows can briefly hold a deleted file); print_file is new.

function remove_lines(file, start, count)
    numbers = collect(start:start+count-1)

    f = open(file)
    lines = readlines(f, keep=true)
    close(f)

    if maximum(numbers) > length(lines)
        println(basename(file), ": detected extraneous line number")
        return
    end

    deleteat!(lines, sort(unique(numbers)))
    f = open(file, "w")
    write(f, join(lines))
    close(f)
end

function print_file(file, message)
    println("\nContents of ", basename(file), " ", message, ":")
    for line in eachline(file)
        println(strip(line))
    end
end

# Windows can briefly hold a deleted file: retry the removal up to 50 times, 20 ms apart.
function remove_work()
    for _ in 1:50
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
mkpath("work_jl")
cp("rsc/input_original.txt", "work_jl/input.txt")
print_file("work_jl/input.txt", "before removal")
remove_lines("work_jl/input.txt", 2, 3)
print_file("work_jl/input.txt", "after removal of 3 lines starting from the second")
remove_work()
