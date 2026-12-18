# Rosetta Code: Terminal control/Dimensions - https://rosettacode.org/wiki/Terminal_control/Dimensions
# Transliterated from main_swift.swift (Rosetta Code has no Mojo solution; the ioctl TIOCGWINSZ code of the Rosetta Code C solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
from std.ffi import external_call
from std.memory import alloc, dealloc, Layout


def main():
    var columns = 80  # fallback when stdout is not a console (D65)
    var rows = 25
    comptime tiocgwinsz = 0x5413  # Linux request code
    var buf = alloc(Layout[UInt16](count=4))  # struct winsize: ws_row, ws_col, ws_xpixel, ws_ypixel
    var ws = buf.unsafe_ptr()
    var r = external_call["ioctl", Int32](Int32(1), Int(tiocgwinsz), ws)
    if r == 0:
        rows = Int(ws[unsafe_offset=0])
        columns = Int(ws[unsafe_offset=1])
    dealloc(buf^)
    print("(" + String(columns) + ", " + String(rows) + ")")
