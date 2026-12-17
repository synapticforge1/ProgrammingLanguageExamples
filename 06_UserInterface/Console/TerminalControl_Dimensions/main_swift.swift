// Rosetta Code: Terminal control/Dimensions - https://rosettacode.org/wiki/Terminal_control/Dimensions
// Transliterated from main_c.c (Rosetta Code has no Swift solution; the ioctl TIOCGWINSZ code of the Rosetta Code C solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import Foundation

var columns = 80 // fallback when stdout is not a console (D65)
var rows = 25
var ws = winsize()
if ioctl(1, UInt(TIOCGWINSZ), &ws) == 0 {
    columns = Int(ws.ws_col)
    rows = Int(ws.ws_row)
}
print("(\(columns), \(rows))")
