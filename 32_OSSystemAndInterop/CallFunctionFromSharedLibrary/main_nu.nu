# Rosetta Code: Call a function in a shared library - https://rosettacode.org/wiki/Call_a_function_in_a_shared_library
# Transliterated from main_c.c (Rosetta Code has no Nu solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Exempt (D38): Nu has no FFI to load a shared library, so this is the task's internal fallback only (no library).
def myopenimage [path: string, handle: int] {
    print -e $"internal openimage opens ($path)..."
    $handle
}

let imghandle = myopenimage "path/to/image" 0
print $"opened with handle ($imghandle)"
