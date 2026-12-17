# Rosetta Code: Terminal control/Preserve screen - https://rosettacode.org/wiki/Terminal_control/Preserve_screen
# Adapted from the Rosetta Code Julia solution (GFDL 1.3) (D65: no sleep, countdown lines match the shared output). See ATTRIBUTION.md.
const ESC = "\u001B" # escape code

print("$ESC[?1049h$ESC[H\n")
println("Alternate buffer!")
foreach(x -> println("Going back in: $x"), 5:-1:1)
print("$ESC[?1049l\n")
