# Rosetta Code: Truncate a file - https://rosettacode.org/wiki/Truncate_a_file
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Nu has no truncate command: the first bytes are written back (`first`, `save --force`), one of the methods the task allows.
def truncate-file [name: string, new_size: int] {
  if not ($name | path exists) {
    print "File not found"
    return
  }
  if $new_size >= (ls $name | get 0.size | into int) {
    print "Requested file size isn't less than existing size"
    return
  }
  let kept = (open --raw $name | first $new_size)
  $kept | save --force --raw $name
  print $"Truncated test.txt to ($new_size) bytes"
}

def size [name: string] { ls $name | get 0.size | into int }

# retries removal (Windows can briefly hold a deleted file)
def remove-work [] {
  for _ in 1..50 {
    try { rm -rf work_nu }
    if not ("work_nu" | path exists) { return }
    sleep 20ms
  }
  rm -rf work_nu
}

remove-work
mkdir work_nu
let path = "work_nu/test.txt"
cp rsc/test.txt $path
print $"before: test.txt has (size $path) bytes"
truncate-file $path 10
print $"after: test.txt has (size $path) bytes: (open --raw $path | decode utf-8)"
truncate-file $path 10
truncate-file "work_nu/missing.txt" 5
remove-work
