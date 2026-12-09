# Rosetta Code: Natural sorting - https://rosettacode.org/wiki/Natural_sorting
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
let acc = ["À" "A" "Á" "A" "Â" "A" "Ã" "A" "Ä" "A" "Å" "A" "Ç" "C" "È" "E" "É" "E" "Ê" "E" "Ë" "E" "Ì" "I" "Í" "I" "Î" "I" "Ï" "I" "Ñ" "N" "Ò" "O" "Ó" "O" "Ô" "O" "Õ" "O" "Ö" "O" "Ø" "O" "Ù" "U" "Ú" "U" "Û" "U" "Ü" "U" "Ý" "Y" "Ÿ" "Y" "à" "a" "á" "a" "â" "a" "ã" "a" "ä" "a" "å" "a" "ç" "c" "è" "e" "é" "e" "ê" "e" "ë" "e" "ì" "i" "í" "i" "î" "i" "ï" "i" "ñ" "n" "ò" "o" "ó" "o" "ô" "o" "õ" "o" "ö" "o" "ø" "o" "ù" "u" "ú" "u" "û" "u" "ü" "u" "ý" "y" "ÿ" "y"]
let lig = ["Æ" "AE" "Ĳ" "IJ" "Œ" "OE" "æ" "ae" "ĳ" "ij" "œ" "oe"]
let misc = ["ß" "ss" "ſ" "s" "ʒ" "s"]

def replace-pairs [s: string, p: list<string>] {
  mut r = $s
  for i in (0..<($p | length) | where { |i| $i mod 2 == 0 }) {
    $r = ($r | str replace --all ($p | get $i) ($p | get ($i + 1)))
  }
  $r
}

def selector1 [s: string] { $s | str trim --left --char ' ' }
def selector2 [s: string] { $s | str replace --all --regex ' {2,}' ' ' }
def selector3 [s: string] { $s | str replace --all --regex '\s' ' ' }
def selector4 [s: string] { $s | str downcase }
def selector5 [s: string] {
  mut out = ""
  mut run = ""
  for c in ($s | split chars) {
    if $c =~ '^\d$' {
      $run = $run + $c
    } else {
      if $run != "" { $out = $out + ($run | fill --alignment right --character '0' --width 20); $run = "" }
      $out = $out + $c
    }
  }
  if $run != "" { $out = $out + ($run | fill --alignment right --character '0' --width 20) }
  $out
}
def selector6 [s: string] {
  let l = ($s | str downcase)
  if ($l | str starts-with "the ") { return ($s | str substring 4..) }
  if ($l | str starts-with "an ") { return ($s | str substring 3..) }
  if ($l | str starts-with "a ") { return ($s | str substring 2..) }
  $s
}

def key [n: int, s: string] {
  match $n {
    1 => (selector1 $s)
    2 => (selector2 $s)
    3 => (selector3 $s)
    4 => (selector4 $s)
    5 => (selector5 $s)
    6 => (selector6 $s)
    7 => (replace-pairs $s $acc | str downcase)
    8 => (replace-pairs $s $lig)
    _ => (replace-pairs $s $misc)
  }
}

def display [s: string] {
  $s | str replace --all (char tab) '\t' | str replace --all (char nl) '\n' | str replace --all (char -u '0b') '\u000b' | str replace --all (char -u '0c') '\u000c' | str replace --all (char cr) '\r'
}

let lists = [
  ["ignore leading spaces: 2-2" " ignore leading spaces: 2-1" "  ignore leading spaces: 2+0" "   ignore leading spaces: 2+1"]
  ["ignore m.a.s spaces: 2-2" "ignore m.a.s  spaces: 2-1" "ignore m.a.s   spaces: 2+0" "ignore m.a.s    spaces: 2+1"]
  [$"Equiv. spaces: 3-3" $"Equiv.(char cr)spaces: 3-2" $"Equiv.(char -u '0c')spaces: 3-1" $"Equiv.(char -u '0b')spaces: 3+0" $"Equiv.(char nl)spaces: 3+1" $"Equiv.(char tab)spaces: 3+2"]
  ["cASE INDEPENENT: 3-2" "caSE INDEPENENT: 3-1" "casE INDEPENENT: 3+0" "case INDEPENENT: 3+1"]
  ["foo100bar99baz0.txt" "foo100bar10baz0.txt" "foo1000bar99baz10.txt" "foo1000bar99baz9.txt"]
  ["The Wind in the Willows" "The 40th step more" "The 39 steps" "Wanda"]
  ["Equiv. ý accents: 2-2" "Equiv. Ý accents: 2-1" "Equiv. y accents: 2+0" "Equiv. Y accents: 2+1"]
  ["Ĳ ligatured ij" "no ligature"]
  ["Start with an ʒ: 2-2" "Start with an ſ: 2-1" "Start with an ß: 2+0" "Start with an s: 2+1"]
]

print "The 9 string lists, sorted 'naturally':\n"
for li in 0..<9 {
  if $li > 0 { print "" }
  let n = $li + 1
  let sorted = ($lists | get $li | each { |s| {k: (key $n $s), s: $s} } | sort-by k)
  for item in $sorted {
    let shown = if $li == 2 { display $item.s } else { $item.s }
    print $"'($shown)'"
  }
}
