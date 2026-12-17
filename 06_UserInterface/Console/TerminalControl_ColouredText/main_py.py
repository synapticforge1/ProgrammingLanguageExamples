# Rosetta Code: Terminal control/Coloured text - https://rosettacode.org/wiki/Terminal_control/Coloured_text
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Changed (D65): colorama replaced by the raw ANSI codes it writes (colorama strips them when stdout is a pipe, and
# its autoreset becomes an explicit reset at the end of each line). NO_COLOR is ignored on purpose: the task is to write colour codes.
ESC = "\x1b["
RESET = ESC + "0m"
RED, YELLOW, GREEN, BLUE, MAGENTA, CYAN = (ESC + str(n) + "m" for n in (31, 33, 32, 34, 35, 36))
BG_BLUE, BG_YELLOW = ESC + "44m", ESC + "43m"
BRIGHT, NORMAL = ESC + "1m", ESC + "22m"

print(RED + "FATAL ERROR! Cannot write to /boot/vmlinuz-3.2.0-33-generic" + RESET)
print(BG_BLUE + YELLOW + "What a cute console!" + RESET)
print("This is an %simportant%s word" % (BRIGHT, NORMAL) + RESET)
print(YELLOW + "Rosetta Code!" + RESET)
print(CYAN + "Rosetta Code!" + RESET)
print(GREEN + "Rosetta Code!" + RESET)
print(MAGENTA + "Rosetta Code!" + RESET)
print(BG_YELLOW + BLUE + BRIGHT + " " * 40 + " == Good Bye!" + RESET)
