# Rosetta Code: Create a file - https://rosettacode.org/wiki/Create_a_file
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Works in work_nu/ and skips the filesystem root (D82); removal retries (Windows can briefly hold a deleted file).
# Windows can briefly hold a deleted file, so removal retries.
def remove-work [] {
    for _ in 1..50 {
        try { rm -r -f work_nu }
        if not ("work_nu" | path exists) { return }
        sleep 20ms
    }
}

remove-work
mkdir work_nu

for path in ["docs"] {
    mkdir ($"work_nu/($path)")
    print $"($path) successfully created"
}

for path in ["output.txt"] {
    "" | save ($"work_nu/($path)")
    print $"($path) successfully created"
}

print "Filesystem root skipped (D82): creating files there needs administrator rights"
remove-work
