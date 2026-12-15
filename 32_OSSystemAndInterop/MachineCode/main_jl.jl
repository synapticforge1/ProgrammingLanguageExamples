# Rosetta Code: Machine code - https://rosettacode.org/wiki/Machine_code
# Transliterated from main_c.c (Rosetta Code has no Julia solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# mov eax, ecx ; add eax, edx ; ret   (Windows x64: arguments in ECX, EDX)
code = UInt8[0x89, 0xC8, 0x01, 0xD0, 0xC3]
# MEM_COMMIT|MEM_RESERVE, PAGE_EXECUTE_READWRITE
buf = ccall((:VirtualAlloc, "kernel32"), Ptr{UInt8}, (Ptr{Cvoid}, Csize_t, UInt32, UInt32),
            C_NULL, length(code), 0x1000 | 0x2000, 0x40)
buf == C_NULL && error("VirtualAlloc failed")
unsafe_copyto!(buf, pointer(code), length(code))
c = ccall(buf, Int32, (Int32, Int32), 7, 12)
ccall((:VirtualFree, "kernel32"), Int32, (Ptr{UInt8}, Csize_t, UInt32), buf, 0, 0x8000)  # MEM_RELEASE
println(c)
