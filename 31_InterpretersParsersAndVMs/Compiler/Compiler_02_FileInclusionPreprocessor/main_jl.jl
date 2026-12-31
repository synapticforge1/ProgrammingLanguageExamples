# Rosetta Code: Compiler/Simple file inclusion pre processor - https://rosettacode.org/wiki/Compiler/Simple_file_inclusion_pre_processor
# Based on the Rosetta Code Julia solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
# Changed: reads rsc/input.txt when no file is given (D59). Syntax: include("file") with whitespace on both sides; one pass, no nested includes.
# preprocess.jl convert includes to file contenets

infile = length(ARGS) > 0 ? ARGS[1] : "rsc/input.txt"
outfile = length(ARGS) > 1 ? ARGS[2] : stdout

function includefile(s)
    try
        m = match(r"(\s)include\(\"([^\"]+)\"\)(\s)", s)
        return m.captures[1] * read(m.captures[2], String) * m.captures[3]
    catch y
        @warn y
        return s
    end
end

input = read(infile, String)
output = replace(input, r"\sinclude\(\"[^\"]+\"\)\s" => includefile)
write(outfile, output)
