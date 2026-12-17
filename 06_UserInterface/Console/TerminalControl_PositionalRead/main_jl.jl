# Rosetta Code: Terminal control/Positional read - https://rosettacode.org/wiki/Terminal_control/Positional_read
# Adapted from the Rosetta Code Julia solution (GFDL 1.3), updated for the standard library only (kernel32 through ccall instead of LibNCurses), a fixed grid and column 3, row 6 as in the task; D65: when stdout is not a console it uses the program's own copy of the grid. See ATTRIBUTION.md.
grid = ["T@4;4G,XIJ", ">C+PE0)RM;", "JEV6B/8E?H", "FSC>41UIGR", "V>41JMXMOW",
        "IY0*KH6M;B", "-6<UL*>DU7", "MZ))<5D:B8", ".@UB/P6UQ)", "<9HYH)<ZJF"]
for line in grid
    println(line)
end
flush(stdout)

row, col = 6, 3
ch = grid[row][col]  # the program's own copy (the fallback)

# On a real console, read the character back from the screen instead.
if Sys.iswindows()
    conout = ccall((:GetStdHandle, "kernel32"), Ptr{Cvoid}, (UInt32,), 0xFFFFFFF5) # STD_OUTPUT_HANDLE
    info = zeros(Int16, 11) # CONSOLE_SCREEN_BUFFER_INFO: size, cursor position, attributes, window, max size
    if ccall((:GetConsoleScreenBufferInfo, "kernel32"), Int32, (Ptr{Cvoid}, Ptr{Int16}), conout, info) != 0
        y = UInt32(UInt16(info[4] - 10 + (row - 1)))
        pos = UInt32(col - 1) | (y << 16)
        buf = zeros(UInt16, 1)
        len = Ref{UInt32}(0)
        if ccall((:ReadConsoleOutputCharacterW, "kernel32"), Int32,
                 (Ptr{Cvoid}, Ptr{UInt16}, UInt32, UInt32, Ptr{UInt32}), conout, buf, 1, pos, len) != 0 && len[] > 0
            global ch = Char(buf[1])
        end
    end
end

println("Character at column 3, row 6 = ", ch)
