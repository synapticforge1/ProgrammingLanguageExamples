# Rosetta Code: User input/Graphical - https://rosettacode.org/wiki/User_input/Graphical
# Adapted from the Rosetta Code Julia solution (GFDL 1.3), updated for this toolchain (D67: Win32 controls through ccall; the RC solution needs Gtk4, which is not installed). See ATTRIBUTION.md.
# The RC window (a label, a text entry and a number entry) is kept as Win32 controls. The program fills the
# fields itself, reads them back, prints what it read and closes the window after about one second.

const WS_CHILD = 0x40000000
const WS_VISIBLE = 0x10000000
const WS_BORDER = 0x00800000
const WS_OVERLAPPEDWINDOW = 0x00CF0000
const ES_AUTOHSCROLL = 0x80
const ES_NUMBER = 0x2000

make(style, cls, text, x, y, w, h, parent) =
    ccall((:CreateWindowExW, "user32"), Ptr{Cvoid},
          (UInt32, Cwstring, Cwstring, UInt32, Cint, Cint, Cint, Cint, Ptr{Cvoid}, Ptr{Cvoid}, Ptr{Cvoid}, Ptr{Cvoid}),
          0, cls, text, style, x, y, w, h, parent, C_NULL, C_NULL, C_NULL)

settext(h, s) = ccall((:SetWindowTextW, "user32"), Cint, (Ptr{Cvoid}, Cwstring), h, s)

function readback(h)
    buf = zeros(UInt16, 256)
    n = ccall((:GetWindowTextW, "user32"), Cint, (Ptr{Cvoid}, Ptr{UInt16}, Cint), h, buf, 256)
    return transcode(String, buf[1:n])
end

function twoentrywindow()
    child = WS_CHILD | WS_VISIBLE
    win = make(WS_OVERLAPPEDWINDOW | WS_VISIBLE, "STATIC", "Insert values", 100, 100, 360, 180, C_NULL)
    make(child, "STATIC", "Enter some text", 10, 14, 110, 22, win)
    txtent = make(child | WS_BORDER | ES_AUTOHSCROLL, "EDIT", "", 130, 10, 200, 24, win)
    make(child, "STATIC", "Enter 75000", 10, 50, 110, 22, win)
    nument = make(child | WS_BORDER | ES_NUMBER, "EDIT", "", 130, 46, 200, 24, win)
    make(child, "BUTTON", "Ok", 130, 86, 80, 28, win)
    println("Window created")

    # The program fills the controls itself (no human at the keyboard).
    settext(txtent, "Hello, World")
    settext(nument, "75000")
    ccall((:ShowWindow, "user32"), Cint, (Ptr{Cvoid}, Cint), win, 5)

    # Keep the window on screen and serviced for about one second.
    msg = zeros(UInt8, 64)
    t0 = time_ns()
    while time_ns() - t0 < 1_000_000_000
        while ccall((:PeekMessageW, "user32"), Cint, (Ptr{UInt8}, Ptr{Cvoid}, UInt32, UInt32, UInt32), msg, C_NULL, 0, 0, 1) != 0
            ccall((:TranslateMessage, "user32"), Cint, (Ptr{UInt8},), msg)
            ccall((:DispatchMessageW, "user32"), Cptrdiff_t, (Ptr{UInt8},), msg)
        end
        ccall((:MsgWaitForMultipleObjects, "user32"), UInt32, (UInt32, Ptr{Cvoid}, Cint, UInt32, UInt32), 0, C_NULL, 0, 20, 0x04FF)
    end

    # Read the controls back.
    println("String entered: ", readback(txtent))
    println("Integer entered: ", parse(Int, readback(nument)))

    ccall((:DestroyWindow, "user32"), Cint, (Ptr{Cvoid},), win)
    println("Window closed")
end

twoentrywindow()
