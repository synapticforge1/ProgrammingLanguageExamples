# Rosetta Code: Remove lines from a file - https://rosettacode.org/wiki/Remove_lines_from_a_file
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Works in a fresh work_nu/ folder (D82): copies rsc/input_original.txt there, removes 3 lines from line 2, prints before and after, cleans up. Retries removal (Windows can briefly hold a deleted file).
# Windows can briefly hold a deleted file: retry the removal up to 50 times, 20 ms apart.
def remove_work [] {
    for _ in 1..50 {
        try { rm -r -f work_nu }
        if not ("work_nu" | path exists) { return }
        sleep 20ms
    }
    error make {msg: "cannot remove work_nu"}
}

def remove_lines [file: string, start_line: int, num_lines: int] {
    if not ($file | path exists) {
        print $"($file | path basename) does not exist"
        return
    }
    let text = (open --raw $file)
    let lines = ($text | lines)
    let size = ($lines | length)
    if $start_line > $size {
        print "The starting line is beyond the length of the file"
        return
    }
    mut n = $num_lines
    if ($start_line + $num_lines - 1) > $size {
        print "Attempting to remove some lines which are beyond the end of the file"
        $n = $size - $start_line + 1
    }
    let kept = ($lines | enumerate | where {|e| $e.index < ($start_line - 1) or $e.index >= ($start_line - 1 + $n) } | get item)
    # keep the file's final newline, if it had one
    let tail = if ($text | str ends-with "\n") { "\n" } else { "" }
    (($kept | str join "\n") + $tail) | save -f $file
}

def print_file [file: string, message: string] {
    if not ($file | path exists) {
        print $"($file | path basename) does not exist"
        return
    }
    print $"\nContents of ($file | path basename) ($message):"
    for line in (open --raw $file | lines) {
        print ($line | str trim)
    }
}

remove_work
mkdir work_nu
cp rsc/input_original.txt work_nu/input.txt

print_file work_nu/input.txt "before removal"
remove_lines work_nu/input.txt 2 3
print_file work_nu/input.txt "after removal of 3 lines starting from the second"
remove_work
