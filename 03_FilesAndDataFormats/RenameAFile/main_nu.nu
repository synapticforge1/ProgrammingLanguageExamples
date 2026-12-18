# Rosetta Code: Rename a file - https://rosettacode.org/wiki/Rename_a_file
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Changed (D82): works in a fresh work_nu/ copy of docs/ (removed at the end) so the folder stays unchanged, and skips the filesystem root (needs administrator rights). Windows can briefly lock a just-written directory, so a failed rename is retried. Removal of the work folder is retried too (Windows can briefly hold a deleted file).

# Move a file or directory, retrying while the system holds it.
def rename-to [from: string, to: string] {
    for attempt in 1..99 {
        let ok = (try { mv $from $to; true } catch { false })
        if $ok { return }
        sleep 20ms
    }
    mv $from $to
}

# Remove the work folder, retrying while it is still there (the folder can briefly be held after a delete).
def remove-work [] {
    for attempt in 1..50 {
        try { if ("work_nu" | path exists) { rm -r work_nu } }
        if not ("work_nu" | path exists) { return }
        sleep 20ms
    }
    error make {msg: "cannot remove work_nu"}
}

remove-work
mkdir work_nu/docs
cp docs/input.txt work_nu/docs/input.txt

rename-to work_nu/docs/input.txt work_nu/docs/output.txt
print "Renamed docs/input.txt to docs/output.txt"
rename-to work_nu/docs work_nu/mydocs
print "Renamed docs to mydocs"
print $"mydocs/output.txt exists: ("work_nu/mydocs/output.txt" | path exists)"
remove-work
print "Filesystem root: skipped (needs administrator rights)"
