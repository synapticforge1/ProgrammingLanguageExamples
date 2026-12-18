# Rosetta Code: Read a specific line from a file - https://rosettacode.org/wiki/Read_a_specific_line_from_a_file
# Based on the Rosetta Code Julia solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
lines = open(readlines, "rsc/input.txt")
if length(lines) < 7
    println("There are only ", length(lines), " lines in the file")
else
    line7 = strip(lines[7])
    println(isempty(line7) ? "The seventh line is empty" : "The seventh line is : " * line7)
end
