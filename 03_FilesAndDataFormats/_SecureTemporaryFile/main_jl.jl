# Rosetta Code: Secure temporary file - https://rosettacode.org/wiki/Secure_temporary_file
# Based on the Rosetta Code Julia solution (GFDL 1.3), adapted to the shared output. See ATTRIBUTION.md.
msg = "Hello, temporary file"

(fname, tio) = mktemp()
println("Temporary file created exclusively - Exists: ", isfile(fname))
println(tio, msg)
close(tio)
println("Wrote and read back: ", chomp(read(fname, String)))
rm(fname)
println("Cleanup Check - Exists: ", isfile(fname))
