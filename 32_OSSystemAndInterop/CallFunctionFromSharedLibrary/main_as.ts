// Rosetta Code: Call a function in a shared library - https://rosettacode.org/wiki/Call_a_function_in_a_shared_library
// Transliterated from main_c.c (Rosetta Code has no AssemblyScript solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Exempt (D38): WASI cannot load a native shared library, so this is the task's internal fallback only (no library).
let handle: i32 = 0;

function myOpenImage(path: string): i32 {
  process.stderr.write("internal openimage opens " + path + "...\n");
  return handle++;
}

const imghandle = myOpenImage("path/to/image");
console.log("opened with handle " + imghandle.toString());
