# Rosetta Code: Terminal control/Positional read - https://rosettacode.org/wiki/Terminal_control/Positional_read
# Transliterated from main_swift.swift (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# Mojo here runs on Linux (WSL), which has no console screen-buffer read, so it has only the D65 fallback: the program's own copy of the grid.
def main() raises:
    var grid: List[String] = [
        "T@4;4G,XIJ", ">C+PE0)RM;", "JEV6B/8E?H", "FSC>41UIGR", "V>41JMXMOW",
        "IY0*KH6M;B", "-6<UL*>DU7", "MZ))<5D:B8", ".@UB/P6UQ)", "<9HYH)<ZJF",
    ]
    for line in grid:
        print(line)

    var c = String(grid[5][byte=2:3])  # the program's own copy of column 3, row 6
    print("Character at column 3, row 6 =", c)
