# Rosetta Code: Terminal control/Cursor positioning - https://rosettacode.org/wiki/Terminal_control/Cursor_positioning
# Based on the Rosetta Code Julia solution (GFDL 1.3). See ATTRIBUTION.md.
const ESC = "\u001B"

gotoANSI(x, y) = print("$ESC[$(y);$(x)H")

gotoANSI(3, 6)
println("Hello")
