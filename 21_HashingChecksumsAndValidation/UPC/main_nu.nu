# Rosetta Code: UPC - https://rosettacode.org/wiki/UPC
# Transliterated from main_ts.ts (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
const LEFT_DIGITS = [
  "   ## #", "  ##  #", "  #  ##", " #### #", " #   ##",
  " ##   #", " # ####", " ### ##", " ## ###", "   # ##"
]
const END_SENTINEL = "# #"
const MID_SENTINEL = " # # "

# index of part in pats, or -1
def lookup [part: string, pats: list<string>] {
  let found = ($pats | enumerate | where item == $part | get index)
  if ($found | is-empty) { -1 } else { $found | first }
}

def take [s: string, pos: int, len: int] {
  if ($pos + $len) <= ($s | str length) {
    $s | str substring $pos..<($pos + $len)
  } else {
    ""
  }
}

# returns {valid, digits}; digits holds what was read before any failure
def decode [candidate: string, left: list<string>, right: list<string>] {
  mut pos = 0
  mut out = []
  if (take $candidate $pos ($END_SENTINEL | str length)) != $END_SENTINEL {
    return {valid: false, digits: $out}
  }
  $pos += ($END_SENTINEL | str length)

  for _ in 0..<6 {
    let d = (lookup (take $candidate $pos 7) $left)
    if $d < 0 { return {valid: false, digits: $out} }
    $out = ($out | append $d)
    $pos += 7
  }

  if (take $candidate $pos ($MID_SENTINEL | str length)) != $MID_SENTINEL {
    return {valid: false, digits: $out}
  }
  $pos += ($MID_SENTINEL | str length)

  for _ in 0..<6 {
    let d = (lookup (take $candidate $pos 7) $right)
    if $d < 0 { return {valid: false, digits: $out} }
    $out = ($out | append $d)
    $pos += 7
  }

  if (take $candidate $pos ($END_SENTINEL | str length)) != $END_SENTINEL {
    return {valid: false, digits: $out}
  }

  mut sum = 0
  for i in 0..<($out | length) {
    let v = ($out | get $i)
    $sum += (if ($i mod 2) == 0 { $v * 3 } else { $v })
  }
  {valid: (($sum mod 10) == 0), digits: $out}
}

def list-string [digits: list<int>] {
  "[" + ($digits | each { |d| $d | into string } | str join ", ") + "]"
}

def decode-upc [input: string, left: list<string>, right: list<string>] {
  let candidate = ($input | str trim)
  let first = (decode $candidate $left $right)
  if $first.valid {
    print (list-string $first.digits)
    return
  }
  let reversed = ($candidate | split chars | reverse | str join)
  let second = (decode $reversed $left $right)
  if $second.valid {
    print $"(list-string $second.digits) Upside down"
  } else if ($second.digits | length) == 12 {
    print "Invalid checksum"
  } else {
    print "Invalid digit(s)"
  }
}

# right-hand digits are the left-hand ones with spaces and hashes swapped
let right = ($LEFT_DIGITS | each { |p| $p | str replace -a ' ' 's' | str replace -a '#' ' ' | str replace -a 's' '#' })

let barcodes = [
  '         # #   # ##  #  ## #   ## ### ## ### ## #### # # # ## ##  #   #  ##  ## ###  # ##  ## ### #  # #       '
  '        # # #   ##   ## # #### #   # ## #   ## #   ## # # # ###  # ###  ##  ## ###  # #  ### ###  # # #         '
  '         # #    # # #  ###  #   #    # #  #   #    # # # # ## #   ## #   ## #   ##   # # #### ### ## # #         '
  '       # # ##  ## ##  ##   #  #   #  # ###  # ##  ## # # #   ## ##  #  ### ## ## #   # #### ## #   # #        '
  '         # # ### ## #   ## ## ###  ##  # ##   #   # ## # # ### #  ## ##  #    # ### #  ## ##  #      # #          '
  '          # #  #   # ##  ##  #   #   #  # ##  ##  #   # # # # #### #  ##  # #### #### # #  ##  # #### # #         '
  '         # #  #  ##  ##  # #   ## ##   # ### ## ##   # # # #  #   #   #  #  ### # #    ###  # #  #   # #        '
  '        # # #    # ##  ##   #  # ##  ##  ### #   #  # # # ### ## ## ### ## ### ### ## #  ##  ### ## # #         '
  '         # # ### ##   ## # # #### #   ## # #### # #### # # #   #  # ###  #    # ###  # #    # ###  # # #       '
  '        # # # #### ##   # #### # #   ## ## ### #### # # # #  ### # ###  ###  # # ###  #    # #  ### # #         '
]

for barcode in $barcodes { decode-upc $barcode $LEFT_DIGITS $right }
