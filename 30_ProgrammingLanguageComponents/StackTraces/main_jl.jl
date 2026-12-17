# Rosetta Code: Stack traces - https://rosettacode.org/wiki/Stack_traces
# Based on the Rosetta Code Julia solution (GFDL 1.3), adapted to print each frame as function and base file name:line, and to stop at the top-level scope, because the frames above it (include, the REPL or editor) vary. See ATTRIBUTION.md.
@noinline inner() = for fr in stacktrace()
    println(fr.func, " at ", basename(string(fr.file)), ":", fr.line)
    fr.func === Symbol("top-level scope") && break
end
@noinline middle() = (inner(); nothing)
@noinline outer() = (middle(); nothing)

outer()
