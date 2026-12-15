# Rosetta Code: System time - https://rosettacode.org/wiki/System_time
# Based on the Rosetta Code Julia solution (GFDL 1.3), adapted to the shared output (D43). See ATTRIBUTION.md.
# D43: the time goes to stderr; stdout gets one check line computed from the year read (verify ignores stderr).
using Printf
ts = time()

@printf(stderr, "The system time is (in ISO 8601 format):\n")
@printf(stderr, "    %s\n", Libc.strftime("%F %T %Z", ts))
year = parse(Int, Libc.strftime("%Y", ts))
println("System time read: year >= 2025: ", year >= 2025)
