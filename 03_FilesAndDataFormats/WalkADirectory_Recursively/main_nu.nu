# Rosetta Code: Walk a directory/Recursively - https://rosettacode.org/wiki/Walk_a_directory/Recursively
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
glob rsc/music/**/*.mp3 --no-dir
| each { |p| $p | path relative-to (pwd | path join rsc music) | path split | str join "/" }
| sort
| each { |n| print $n }
| ignore
