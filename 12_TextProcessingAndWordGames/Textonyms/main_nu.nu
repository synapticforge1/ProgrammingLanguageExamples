# Rosetta Code: Textonyms - https://rosettacode.org/wiki/Textonyms
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const LOCAL_PATH = 'rsc/unixdict.txt'
const DIGITS = '22233344455566677778889999'

# digit text of a word made only of a-z
def to-num [] {
  split chars | each {|c| $DIGITS | str substring (('abcdefghijklmnopqrstuvwxyz' | str index-of $c))..(('abcdefghijklmnopqrstuvwxyz' | str index-of $c)) } | str join
}

let words = open $LOCAL_PATH | str downcase | lines | str trim | where { $in != '' }
let valid = $words | where { $in =~ '^[a-z]+$' }
let groups = $valid | each {|w| {num: ($w | to-num), word: $w} } | group-by num
let table = $groups | items {|k, v| {num: $k, words: ($v | get word)} }
let more_than_one = $table | where { ($in.words | length) > 1 } | length
let max_per_num = $table | get words | each { length } | math max

print $"Read ($words | length) words from '($LOCAL_PATH)'"
print $"\nThere are ($valid | length) words in ($LOCAL_PATH) which can be represented by the Textonyms mapping."
print $"They require ($table | length) digit combinations to represent them."
print $"($more_than_one) digit combinations represent Textonyms."
print $"\nThe numbers mapping to the most words map to ($max_per_num) words each:"
for row in ($table | where { ($in.words | length) == $max_per_num } | sort-by num) {
  print $"  ($row.num) maps to: ($row.words | str join ', ')"
}

# Interactive conversions: fixed moves instead of stdin, so the output is deterministic
for move in ['269' 'paw' 'home' '12' '9999999999' ''] {
  print $"\nType a number or a word to get the translation and textonyms: ($move)"
  let inp = $move | str trim | str downcase
  if $inp == '' {
    print 'Thank you'
    break
  }
  if $inp =~ '^[2-9]+$' {
    let w = $groups | get -o $inp
    if $w == null {
      print $"  Number ($inp) has no textonyms in the dictionary."
    } else {
      print $"  Number ($inp) has the following textonyms in the dictionary: ($w | get word | str join ', ')"
    }
  } else if $inp =~ '^[a-z]+$' {
    let num = $inp | to-num
    let w = $groups | get -o $num | default [] | get -o word | default []
    let not = if $inp in $w { '' } else { "n't" }
    print $"  Word ($inp) is($not) in the dictionary and is number ($num) with textonyms: ($w | str join ', ')"
  } else {
    print $"  I don't understand '($inp)'"
  }
}
