# Rosetta Code: Menu - https://rosettacode.org/wiki/Menu
# Written for this collection from the task description (D67: a real Win32 window through ccall; the Rosetta Code Menu solutions are console menus). Task text: GFDL 1.3. See ATTRIBUTION.md.

function menu_string(popup, id)
    buf = zeros(UInt16, 64)
    n = ccall((:GetMenuStringW, "user32"), Cint, (Ptr{Cvoid}, UInt32, Ptr{UInt16}, Cint, UInt32), popup, id, buf, 64, 0)
    String(transcode(UInt8, buf[1:n]))
end

labels = ["1: fee fie", "2: huff and puff", "3: mirror mirror", "4: tick tock", "5: Exit"]
hwnd = ccall((:CreateWindowExW, "user32"), Ptr{Cvoid},
             (UInt32, Cwstring, Cwstring, UInt32, Cint, Cint, Cint, Cint, Ptr{Cvoid}, Ptr{Cvoid}, Ptr{Cvoid}, Ptr{Cvoid}),
             0, "STATIC", "M E N U", 0x10CF0000, 100, 100, 500, 450, C_NULL, C_NULL, C_NULL, C_NULL)
bar = ccall((:CreateMenu, "user32"), Ptr{Cvoid}, ())
popup = ccall((:CreatePopupMenu, "user32"), Ptr{Cvoid}, ())
for (i, l) in enumerate(labels)
    ccall((:AppendMenuW, "user32"), Cint, (Ptr{Cvoid}, UInt32, UInt, Cwstring), popup, 0, i, l)
end
ccall((:AppendMenuW, "user32"), Cint, (Ptr{Cvoid}, UInt32, UInt, Cwstring), bar, 0x10, UInt(popup), "M E N U")
ccall((:SetMenu, "user32"), Cint, (Ptr{Cvoid}, Ptr{Cvoid}), hwnd, bar)
ccall((:ShowWindow, "user32"), Cint, (Ptr{Cvoid}, Cint), hwnd, 5)
println("Window created: M E N U")

println("Menu items: ", ccall((:GetMenuItemCount, "user32"), Cint, (Ptr{Cvoid},), popup))
for i in 1:5
    println(menu_string(popup, i))
end

# choose item 3 as the user would: the menu sends WM_COMMAND with the item id
ccall((:PostMessageW, "user32"), Cint, (Ptr{Cvoid}, UInt32, UInt, Int), hwnd, 0x0111, 3, 0)
msg = zeros(UInt64, 6)   # MSG: hwnd, message (+padding), wParam, lParam, time, pt
while true
    r = ccall((:PeekMessageW, "user32"), Cint, (Ptr{UInt64}, Ptr{Cvoid}, UInt32, UInt32, UInt32), msg, C_NULL, 0, 0, 1)
    r != 0 && (msg[2] & 0xffffffff) == 0x0111 && break
end
id = msg[3]
text = menu_string(popup, id)
println("Menu item invoked: ", id)
println("You chose : ", text[4:end])

ccall((:Sleep, "kernel32"), Cvoid, (UInt32,), 1000)
ccall((:DestroyWindow, "user32"), Cint, (Ptr{Cvoid},), hwnd)
println(ccall((:IsWindow, "user32"), Cint, (Ptr{Cvoid},), hwnd) != 0 ? "Window open" : "Window closed")
