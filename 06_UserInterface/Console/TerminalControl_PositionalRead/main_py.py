# Rosetta Code: Terminal control/Positional read - https://rosettacode.org/wiki/Terminal_control/Positional_read
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Changed (D65): plain output of a fixed grid instead of curses and random characters, no getch; the character is read back from the Windows console when stdout is one, otherwise from the program's own copy of the grid.
import struct
import sys


# Print a fixed text in a 10x10 grid
grid = ["T@4;4G,XIJ", ">C+PE0)RM;", "JEV6B/8E?H", "FSC>41UIGR", "V>41JMXMOW",
        "IY0*KH6M;B", "-6<UL*>DU7", "MZ))<5D:B8", ".@UB/P6UQ)", "<9HYH)<ZJF"]
for line in grid:
    print(line)
sys.stdout.flush()

# Read
icol = 3 - 1
irow = 6 - 1
ch = grid[irow][icol]  # the program's own copy (the fallback)
if sys.platform == "win32":
    import ctypes
    from ctypes import wintypes
    k32 = ctypes.windll.kernel32
    k32.GetStdHandle.restype = wintypes.HANDLE
    k32.GetConsoleScreenBufferInfo.argtypes = [wintypes.HANDLE, ctypes.c_char_p]
    k32.ReadConsoleOutputCharacterW.argtypes = [wintypes.HANDLE, ctypes.c_wchar_p, wintypes.DWORD,
                                                wintypes.DWORD, ctypes.POINTER(wintypes.DWORD)]
    h = k32.GetStdHandle(-11)
    csbi = ctypes.create_string_buffer(22)
    if k32.GetConsoleScreenBufferInfo(h, csbi):  # fails when stdout is not a console
        cursor_y = struct.unpack("hhhhHhhhhhh", csbi.raw)[3]
        coord = icol | ((cursor_y - 10 + irow) << 16)  # COORD passed by value
        buf = ctypes.create_unicode_buffer(2)
        count = wintypes.DWORD(0)
        if k32.ReadConsoleOutputCharacterW(h, buf, 1, coord, ctypes.byref(count)) and count.value > 0:
            ch = buf[0]

# Show result
print('Character at column 3, row 6 = ' + ch)
