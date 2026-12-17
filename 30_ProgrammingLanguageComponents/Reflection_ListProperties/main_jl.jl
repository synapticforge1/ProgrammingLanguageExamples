# Rosetta Code: Reflection/List properties - https://rosettacode.org/wiki/Reflection/List_properties
# Based on the Rosetta Code Julia solution (GFDL 1.3), adapted to the shared test data. See ATTRIBUTION.md.
# The RC solution dumps now(); a fixed DateTime keeps the output the same on every run.
using Dates

for obj in (Int, 1, 1:10, collect(1:10), DateTime(2017, 10, 4, 18, 3, 33, 691))
    println("\nObject: $obj\nDescription:")
    dump(obj)
end
