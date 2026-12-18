# Rosetta Code: Walk a directory/Non-recursively - https://rosettacode.org/wiki/Walk_a_directory/Non-recursively
# Based on the Rosetta Code Julia solution (GFDL 1.3), adapted to print bare names from rsc. See ATTRIBUTION.md.
function listfiles(dirname, exten; casesensitive=false)
    for filename in sort(readdir(dirname))
        if endswith(filename, exten) || !casesensitive &&
           endswith(lowercase(filename), lowercase(exten))
            fullname = joinpath(dirname, filename)
            if isfile(fullname)
                println(filename)
            end
        end
    end
end

listfiles("rsc", ".mp3")
