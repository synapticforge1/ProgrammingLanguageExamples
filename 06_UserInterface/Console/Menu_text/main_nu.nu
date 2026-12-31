# Rosetta Code: Menu - https://rosettacode.org/wiki/Menu
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Note (Nu): its own `input` waits for a console when stdin is a pipe, so the answers are read by the external findstr (Windows) or cat,
# which inherits this process's stdin and echoes its lines; they are taken from that list one at a time.
let items = ["fee fie", "huff and puff", "mirror mirror", "tick tock", "Exit"]
let n = ($items | length)
let answers = ((if $nu.os-info.name == "windows" { ^findstr "^" } else { ^cat }) | lines | each {|l| $l | str trim })
mut pos = 0
mut running = true
while $running {
  mut choice = ""
  while $choice == "" {
    print -n "\n   M E N U\n\n"
    for i in 0..<$n {
      print -n $"($i + 1): ($items | get $i)\n"
    }
    print -n $"\nEnter your choice 1 - ($n) : "
    if $pos >= ($answers | length) {
      $choice = "Exit"
    } else {
      let k = (try { $answers | get $pos | into int } catch { 0 })
      $pos += 1
      if $k >= 1 and $k <= $n { $choice = ($items | get ($k - 1)) }
    }
  }
  if $choice == "Exit" {
    print -n "\nGoodbye!\n"
    $running = false
  } else {
    print -n $"\nYou chose : ($choice)\n"
  }
}
