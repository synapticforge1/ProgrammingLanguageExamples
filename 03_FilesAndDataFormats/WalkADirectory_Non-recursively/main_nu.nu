# Rosetta Code: Walk a directory/Non-recursively - https://rosettacode.org/wiki/Walk_a_directory/Non-recursively
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
ls rsc | where type == file | get name | each { |n| $n | path basename } | where { |n| $n | str ends-with ".mp3" } | sort | each { |n| print $n } | ignore
