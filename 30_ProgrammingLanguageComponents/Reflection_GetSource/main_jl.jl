# Rosetta Code: Reflection/Get source - https://rosettacode.org/wiki/Reflection/Get_source
# Based on the Rosetta Code Julia solution (GFDL 1.3), adapted to print the file's base name, not its full path. See ATTRIBUTION.md.
using InteractiveUtils  # @which lives here when the script is not run from the REPL
# Definition
function foo() end

place = @which foo() # where foo is defined
println("The function is defined at: ", place.name, " in file ", basename(string(place.file)), " line ", place.line)
