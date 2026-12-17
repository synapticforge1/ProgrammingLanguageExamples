# Rosetta Code: Terminal control/Cursor movement - https://rosettacode.org/wiki/Terminal_control/Cursor_movement
# Based on the Rosetta Code Julia solution (GFDL 1.3), adapted to the shared output (D65: no pauses, 80 x 24 fallback). See ATTRIBUTION.md.
const ESC = "\u001B" # escape code
const moves = Dict( "left" => "[1D", "right" => "[1C", "up" => "[1A", "down" => "[1B",
                    "linestart" => "[1G", "lineend" => "[80G", "topleft" => "[H", "bottomright" => "[24;80H")

print("$ESC[2J")     # clear terminal first
print("$ESC[10;10H") # move cursor to (10, 10) say
for d in ["left", "right", "up", "down", "linestart", "lineend", "topleft", "bottomright"]
    print("$ESC$(moves[d])")
end
println()
