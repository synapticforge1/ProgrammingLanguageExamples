# Rosetta Code: Read a file line by line - https://rosettacode.org/wiki/Read_a_file_line_by_line
# Based on the Rosetta Code Julia solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
open("rsc/input.txt","r") do f
    for line in eachline(f)
      println(strip(line))
    end
end
