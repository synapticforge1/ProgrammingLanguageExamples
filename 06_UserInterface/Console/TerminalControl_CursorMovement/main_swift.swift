// Rosetta Code: Terminal control/Cursor movement - https://rosettacode.org/wiki/Terminal_control/Cursor_movement
// Transliterated from main_py.py (Rosetta Code has no Swift solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
let ESC = "\u{1B}"
let maxX = 80 // fallback screen size (D65)
let maxY = 24

func put(_ code: String) { print(ESC + code, terminator: "") }

func moveLeft() { put("[1D") }
func moveRight() { put("[1C") }
func moveUp() { put("[1A") }
func moveDown() { put("[1B") }
func moveLineHome() { put("[1G") }
func moveLineEnd() { put("[\(maxX)G") }
func movePageHome() { put("[H") }
func movePageEnd() { put("[\(maxY);\(maxX)H") }

put("[2J")     // clear the screen first
put("[10;10H") // an initial position
moveLeft()
moveRight()
moveUp()
moveDown()
moveLineHome()
moveLineEnd()
movePageHome()
movePageEnd()
print("")
