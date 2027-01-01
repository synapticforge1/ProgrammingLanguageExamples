# Original benchmark from this collection (not a Rosetta Code task): Looping
# Transliterated from main_py.py.
let start = (date now)

# One pipeline builds the string: map each number to text, then join with spaces.
let output = ((1..1000000 | each {|i| $i | into string } | str join " ") + " ")

let elapsed = ((date now) - $start)

# The string itself is not printed (about 6.9 MB); a summary read back from it is.
let numbers = ($output | str trim --right | split row " ")
print $"Built a string of ($numbers | length) numbers: ($output | str length) characters"
print $"Last number: ($numbers | last)"

print -e $"($elapsed / 1ms | into int) milli-s"
