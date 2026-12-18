# Rosetta Code: Write float arrays to a text file - https://rosettacode.org/wiki/Write_float_arrays_to_a_text_file
# Based on the Rosetta Code Julia solution (GFDL 1.3), adapted to work in work_jl/ (D82); the RC code rounds the values and writes them with writedlm, which prints 1.0 and 1.0e11, so each line is written with @sprintf's %g as the task shows; removal retries (Windows can briefly hold a deleted file). See ATTRIBUTION.md.
using Printf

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

xprecision = 3
yprecision = 5
x = [1, 2, 3, 1e11]
y = sqrt.(x)
fmt = Printf.Format("%.$(xprecision)g\t%.$(yprecision)g\n")
open("work_jl/sqrt.dat", "w") do f
    for (a, b) in zip(x, y)
        Printf.format(f, fmt, a, b)
    end
end

# check: read the file back and print it
print(read("work_jl/sqrt.dat", String))
remove_work()
