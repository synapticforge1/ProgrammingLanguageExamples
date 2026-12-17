# Rosetta Code: Window creation - https://rosettacode.org/wiki/Window_creation
# Written for this collection from the task description (the Rosetta Code Julia solution needs the Tk package, a Julia 0.6 package that is not in the standard library; D67: a real window through the Win32 API with ccall). Task text: GFDL 1.3. See ATTRIBUTION.md.

const WS_OVERLAPPEDWINDOW = 0x00CF0000
const WS_VISIBLE = 0x10000000

# STATIC is a system window class; DefWindowProc answers WM_CLOSE by destroying the window.
win = ccall((:CreateWindowExW, "user32"), Ptr{Cvoid},
            (UInt32, Cwstring, Cwstring, UInt32, Int32, Int32, Int32, Int32, Ptr{Cvoid}, Ptr{Cvoid}, Ptr{Cvoid}, Ptr{Cvoid}),
            0, "STATIC", "Hello", WS_OVERLAPPEDWINDOW | WS_VISIBLE, 100, 100, 400, 300, C_NULL, C_NULL, C_NULL, C_NULL)
if win == C_NULL
    println("Window not created")
else
    buf = zeros(UInt16, 64)
    n = ccall((:GetWindowTextW, "user32"), Int32, (Ptr{Cvoid}, Ptr{UInt16}, Int32), win, buf, 64)
    println("Window created: ", transcode(String, buf[1:n]))

    # keep the window open for about a second, handling its messages
    msg = zeros(UInt8, 48)
    t0 = time()
    while time() - t0 < 1.0
        while ccall((:PeekMessageW, "user32"), Int32, (Ptr{UInt8}, Ptr{Cvoid}, UInt32, UInt32, UInt32), msg, C_NULL, 0, 0, 1) != 0
            ccall((:TranslateMessage, "user32"), Int32, (Ptr{UInt8},), msg)
            ccall((:DispatchMessageW, "user32"), Int, (Ptr{UInt8},), msg)
        end
        sleep(0.01)
    end

    ccall((:SendMessageW, "user32"), Int, (Ptr{Cvoid}, UInt32, UInt, Int), win, 0x0010, 0, 0)  # WM_CLOSE: the request to close
    println(ccall((:IsWindow, "user32"), Int32, (Ptr{Cvoid},), win) != 0 ? "Window still open" : "Window closed")
end
