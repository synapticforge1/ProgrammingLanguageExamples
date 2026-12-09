# Rosetta Code: Ordered words - https://rosettacode.org/wiki/Ordered_words
# Adapted from the Rosetta Code Nu solution (GFDL 1.3), updated for Nu 0.117 (filter was renamed where) and the shared output format. See ATTRIBUTION.md.
def 'str is-ordered' [] {
  split chars | window 2 | all { $in.0 <= $in.1 }
}

open 'rsc/unixdict.txt' | lines
| group-by { str length } | sort -n -r
| values | each { where { str is-ordered } }
| skip while { is-empty } | first
| each { print $in } | ignore
