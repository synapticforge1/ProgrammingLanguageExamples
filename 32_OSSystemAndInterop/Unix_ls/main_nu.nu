# Rosetta Code: Unix/ls - https://rosettacode.org/wiki/Unix/ls
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
ls -a . | get name | sort | each { |n| print $n } | ignore
