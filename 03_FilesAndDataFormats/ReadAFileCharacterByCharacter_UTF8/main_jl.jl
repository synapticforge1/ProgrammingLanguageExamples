# Rosetta Code: Read a file character by character/UTF8 - https://rosettacode.org/wiki/Read_a_file_character_by_character/UTF8
# Based on the Rosetta Code Julia solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
open("rsc/input.txt") do f
    while !eof(f)
        c = read(f, Char)
        println(c)
    end
end
