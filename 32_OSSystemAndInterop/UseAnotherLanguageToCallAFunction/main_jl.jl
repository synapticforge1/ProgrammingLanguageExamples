# Rosetta Code: Use another language to call a function - https://rosettacode.org/wiki/Use_another_language_to_call_a_function
# Adapted from the Rosetta Code Julia solution (GFDL 1.3), updated to run as the Query process. See ATTRIBUTION.md.
# D37: host.c (the task's C main) calls Query by starting this program: it reads the buffer capacity as a decimal line on stdin and prints the string and a newline if it fits, nothing if not.
# The RC Query is exported to C; here it is called directly on a raw buffer. The RC text "Hello from Julia!" is the
# task's "Here am I".
function Query(buffer::Ptr{UInt8}, len::Ptr{Csize_t})::Cint
    max_size = unsafe_load(len)
    bytes = codeunits("Here am I")
    max_size < length(bytes) && return 0  # Failure: buffer too small
    for i in 1:length(bytes)
        unsafe_store!(buffer, bytes[i], i)
    end
    unsafe_store!(len, length(bytes))
    return 1
end

line = strip(readline())
if !isempty(line)
    buffer = zeros(UInt8, 1024)
    size = Ref(Csize_t(min(parse(Int, line), length(buffer))))
    GC.@preserve buffer size begin
        if Query(pointer(buffer), Base.unsafe_convert(Ptr{Csize_t}, size)) != 0
            println(String(buffer[1:size[]]))
        end
    end
end
