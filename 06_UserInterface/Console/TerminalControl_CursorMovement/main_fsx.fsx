// Rosetta Code: Terminal control/Cursor movement - https://rosettacode.org/wiki/Terminal_control/Cursor_movement
// Transliterated from main_py.py (Rosetta Code has no F# solution for this task). Task text: GFDL 1.3. See ATTRIBUTION.md.
let ESC = "\u001B"
let maxX = 80 // fallback screen size (D65)
let maxY = 24

let put (code: string) = stdout.Write(ESC + code)

let moveLeft () = put "[1D"
let moveRight () = put "[1C"
let moveUp () = put "[1A"
let moveDown () = put "[1B"
let moveLineHome () = put "[1G"
let moveLineEnd () = put (sprintf "[%dG" maxX)
let movePageHome () = put "[H"
let movePageEnd () = put (sprintf "[%d;%dH" maxY maxX)

put "[2J"     // clear the screen first
put "[10;10H" // an initial position
moveLeft ()
moveRight ()
moveUp ()
moveDown ()
moveLineHome ()
moveLineEnd ()
movePageHome ()
movePageEnd ()
stdout.Write("\n")
stdout.Flush()
