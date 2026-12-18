# Rosetta Code: Write entire file - https://rosettacode.org/wiki/Write_entire_file
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Changed (D82): works in a fresh work_nu/ folder and removes it at the end, so the example folder stays unchanged. Retries removal (Windows can briefly hold a deleted file).
# Remove the work folder, retrying while it still exists (Windows can briefly hold a deleted file).
def remove-work [] {
    for _ in 1..50 {
        if not ("work_nu" | path exists) { return }
        try { rm -r work_nu }
        if not ("work_nu" | path exists) { return }
        sleep 20ms
    }
    error make { msg: "cannot remove work_nu" }
}

remove-work
mkdir work_nu

"Old content, longer than the new text." | save work_nu/filename.txt
print $"wrote filename.txt \(((open --raw work_nu/filename.txt | into binary | bytes length)) bytes\)"

"Sample text." | save --force work_nu/filename.txt
print $"overwrote filename.txt \(((open --raw work_nu/filename.txt | into binary | bytes length)) bytes\)"

print $"read back: (open --raw work_nu/filename.txt)"
remove-work
