# Rosetta Code: Program termination - https://rosettacode.org/wiki/Program_termination
# Transliterated from main_c.c (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Nu has no exit hooks, so the cleanup command is called just before exit 0 (nothing after exit runs).
def cleanup [] {
    print "Cleanup: exit handler ran"
}

let problem = true
print "The program is running"
if $problem {
    print "A problem occurred: exiting early with status 0"
    cleanup
    exit 0
}
print "This line won't be printed"
