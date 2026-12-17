# Rosetta Code: Terminal control/Cursor movement - https://rosettacode.org/wiki/Terminal_control/Cursor_movement
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Changed (D65): curses is replaced by ANSI cursor-movement codes, the functions are called in turn, and the width
# and height are the fixed fallback 80 x 24 (stdout is not a console under verify).
import sys

ESC = "\x1b"
MAXX, MAXY = 80, 24   # fallback screen size (D65)
sys.stdout.reconfigure(newline="\n")

def put(code):
	sys.stdout.write(ESC + code)

#     Demonstrate how to move the cursor one position to the left
def move_left():
	put("[1D")
	
#    Demonstrate how to move the cursor one position to the right
def move_right():
	put("[1C")
	
#    Demonstrate how to move the cursor up one line (without affecting its horizontal position)
def move_up():
	put("[1A")
	
#    Demonstrate how to move the cursor down one line (without affecting its horizontal position)
def move_down():
	put("[1B")

#    Demonstrate how to move the cursor to the beginning of the line
def move_line_home():	
	put("[1G")

#    Demonstrate how to move the cursor to the end of the line
def move_line_end():	
	put("[%dG" % MAXX)

#    Demonstrate how to move the cursor to the top left corner of the screen
def move_page_home():
	put("[H")
	
#    Demonstrate how to move the cursor to the bottom right corner of the screen 
def move_page_end():
	put("[%d;%dH" % (MAXY, MAXX))

put("[2J")      # clear the screen first
put("[10;10H")  # an initial position
for move in (move_left, move_right, move_up, move_down, move_line_home, move_line_end, move_page_home, move_page_end):
	move()
sys.stdout.write("\n")
