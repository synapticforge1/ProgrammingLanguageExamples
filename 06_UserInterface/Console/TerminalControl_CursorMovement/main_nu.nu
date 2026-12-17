# Rosetta Code: Terminal control/Cursor movement - https://rosettacode.org/wiki/Terminal_control/Cursor_movement
# Transliterated from main_py.py (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
let maxx = 80 # fallback screen size (D65)
let maxy = 24

def put [code: string] { print -n ((char --integer 27) + $code) }

def move-left [] { put "[1D" }
def move-right [] { put "[1C" }
def move-up [] { put "[1A" }
def move-down [] { put "[1B" }
def move-line-home [] { put "[1G" }
def move-line-end [] { put $"[($maxx)G" }
def move-page-home [] { put "[H" }
def move-page-end [] { put $"[($maxy);($maxx)H" }

put "[2J"     # clear the screen first
put "[10;10H" # an initial position
move-left
move-right
move-up
move-down
move-line-home
move-line-end
move-page-home
move-page-end
print ""
