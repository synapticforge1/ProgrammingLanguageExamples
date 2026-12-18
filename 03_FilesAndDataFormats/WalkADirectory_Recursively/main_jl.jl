# Rosetta Code: Walk a directory/Recursively - https://rosettacode.org/wiki/Walk_a_directory/Recursively
# Based on the Rosetta Code Julia solution (GFDL 1.3), adapted to walk the fixture tree rsc/music and print the matches as sorted relative paths. See ATTRIBUTION.md.
rootpath = "rsc/music"
pattern  = r".mp3$"

found = String[]
for (root, dirs, files) in walkdir(rootpath)
    for file in files
        if occursin(pattern, file)
            push!(found, replace(relpath(joinpath(root, file), rootpath), "\\" => "/"))
        end
    end
end
for f in sort(found)
    println(f)
end
