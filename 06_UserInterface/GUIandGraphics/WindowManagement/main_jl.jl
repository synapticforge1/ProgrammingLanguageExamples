# Rosetta Code: Window management - https://rosettacode.org/wiki/Window_management
# Transliterated from main_c.c (the Rosetta Code Julia solution needs the Gtk4 package, which is not in the standard library). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Win32 API through ccall, on the predefined STATIC window class; D67: the window closes itself after a second.
using Libdl

const user32 = Libdl.dlopen("user32")
sym(name) = Libdl.dlsym(user32, name)

const WS_OVERLAPPEDWINDOW = 0x00CF0000
const SW_HIDE, SW_MAXIMIZE, SW_SHOW, SW_MINIMIZE, SW_RESTORE = 0, 3, 5, 6, 9

tf(n) = n != 0 ? "true" : "false"

function pump(msg)
    while ccall((:PeekMessageW, "user32"), stdcall, Cint, (Ptr{UInt8}, Ptr{Cvoid}, UInt32, UInt32, UInt32), msg, C_NULL, 0, 0, 1) != 0
        ccall((:TranslateMessage, "user32"), stdcall, Cint, (Ptr{UInt8},), msg)
        ccall((:DispatchMessageW, "user32"), stdcall, Ptr{Cvoid}, (Ptr{UInt8},), msg)
    end
end

function main()
    show(hwnd, cmd) = ccall((:ShowWindow, "user32"), stdcall, Cint, (Ptr{Cvoid}, Cint), hwnd, cmd)
    query(name, hwnd) = ccall(sym(name), stdcall, Cint, (Ptr{Cvoid},), hwnd)
    msg = zeros(UInt8, 48)
    rect = zeros(Int32, 4)

    hwnd = ccall((:CreateWindowExW, "user32"), stdcall, Ptr{Cvoid},
                 (UInt32, Cwstring, Cwstring, UInt32, Cint, Cint, Cint, Cint, Ptr{Cvoid}, Ptr{Cvoid}, Ptr{Cvoid}, Ptr{Cvoid}),
                 0, "STATIC", "Universal Window Manager", WS_OVERLAPPEDWINDOW, 0, 0, 400, 300, C_NULL, C_NULL, C_NULL, C_NULL)
    if hwnd == C_NULL
        println("Window creation failed")
        return
    end
    show(hwnd, SW_SHOW)
    query(:UpdateWindow, hwnd)
    pump(msg)
    println("Window created: Universal Window Manager")

    show(hwnd, SW_HIDE)
    println("Window hidden: visible=", tf(query(:IsWindowVisible, hwnd)))

    show(hwnd, SW_SHOW)
    println("Window shown: visible=", tf(query(:IsWindowVisible, hwnd)))

    show(hwnd, SW_MINIMIZE)
    println("Window minimized: minimized=", tf(query(:IsIconic, hwnd)))

    show(hwnd, SW_RESTORE)
    println("Window restored: minimized=", tf(query(:IsIconic, hwnd)), " maximized=", tf(query(:IsZoomed, hwnd)))

    show(hwnd, SW_MAXIMIZE)
    println("Window maximized: maximized=", tf(query(:IsZoomed, hwnd)))

    show(hwnd, SW_RESTORE)
    println("Window restored: minimized=", tf(query(:IsIconic, hwnd)), " maximized=", tf(query(:IsZoomed, hwnd)))

    move(w, h) = ccall((:MoveWindow, "user32"), stdcall, Cint, (Ptr{Cvoid}, Cint, Cint, Cint, Cint, Cint), hwnd, 100, 80, w, h, 1)
    getrect() = ccall((:GetWindowRect, "user32"), stdcall, Cint, (Ptr{Cvoid}, Ptr{Int32}), hwnd, rect)
    move(400, 300)
    getrect()
    println("Window moved: x=", rect[1], " y=", rect[2])

    move(640, 480)
    getrect()
    println("Window resized: width=", rect[3] - rect[1], " height=", rect[4] - rect[2])

    pump(msg)
    sleep(1)

    query(:DestroyWindow, hwnd)
    pump(msg)
    println("Window closed: exists=", tf(query(:IsWindow, hwnd)))
end

main()
