// Rosetta Code: Terminal control/Preserve screen - https://rosettacode.org/wiki/Terminal_control/Preserve_screen
// Adapted from the Rosetta Code Swift solution (GFDL 1.3) (D65: no sleep, countdown lines match the shared output). See ATTRIBUTION.md.
let ESC = "\u{1B}"
let CSI = ESC+"["   // Control Sequence Introducer
func write(_ text: String...) {
  for txt in text { print(txt, terminator: "") }
}
write(CSI,"?1049h",CSI,"H\n") // open alternate screen
print("Alternate buffer!")
for n in (1...5).reversed() {
    print("Going back in: \(n)")
}
write(CSI,"?1049l\n") // close alternate screen
