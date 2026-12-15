# Rosetta Code: Call a function in a shared library - https://rosettacode.org/wiki/Call_a_function_in_a_shared_library
# Adapted from the Rosetta Code Julia solution (GFDL 1.3), updated to call the fakeimglib library built by verify (D45). See ATTRIBUTION.md.
using Libdl

handle = -1

function myopenimage(path)
    global handle += 1
    println(stderr, "internal openimage opens $path")
    return handle
end

dir = get(ENV, "EXAMPLE_BUILD_DIR", ".")
name = Sys.iswindows() ? "fakeimglib.dll" : "libfakeimglib.so"

lib = dlopen(joinpath(dir, name), throw_error=false)
sym = lib === nothing ? C_NULL : dlsym(lib, :openimage, throw_error=false)
imghandle = if sym === nothing || sym == C_NULL
    # Either fakeimglib or openimage() is missing.
    myopenimage("path/to/image")
else
    ccall(sym, Cint, (Cstring,), "path/to/image")
end
println("opened with handle $imghandle")
