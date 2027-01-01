# Rosetta Code: System time - https://rosettacode.org/wiki/System_time
# Based on the Rosetta Code Julia solution (GFDL 1.3), adapted to the shared output (D43). See ATTRIBUTION.md.
# D43: the time goes to stderr; stdout gets one check line computed from the year read (verify ignores stderr).
# Changed (D102): every language prints the time as YYYY-MM-DD HH:MM:SS UTC.
using Dates
ts = now(UTC)

println(stderr, Dates.format(ts, "yyyy-mm-dd HH:MM:SS"), " UTC")
println("System time read: year >= 2025: ", year(ts) >= 2025)
