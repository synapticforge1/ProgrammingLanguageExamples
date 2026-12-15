// Rosetta Code: Call a function in a shared library - https://rosettacode.org/wiki/Call_a_function_in_a_shared_library
// Transliterated from main_cs.cs (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
open System
open System.IO
open System.Runtime.InteropServices

[<UnmanagedFunctionPointer(CallingConvention.Cdecl)>]
type OpenImage = delegate of [<MarshalAs(UnmanagedType.LPStr)>] path: string -> int

let mutable handle = -1

let myOpenImage (path: string) =
    eprintfn "internal openimage opens %s" path
    handle <- handle + 1
    handle

let dir =
    match Environment.GetEnvironmentVariable "EXAMPLE_BUILD_DIR" with
    | null | "" -> "."
    | d -> d
let name = if OperatingSystem.IsWindows() then "fakeimglib.dll" else "libfakeimglib.so"

let imghandle =
    match NativeLibrary.TryLoad(Path.Combine(dir, name)) with
    | true, lib ->
        match NativeLibrary.TryGetExport(lib, "openimage") with
        | true, fn ->
            let openimage = Marshal.GetDelegateForFunctionPointer<OpenImage> fn
            let r = openimage.Invoke "path/to/image"
            NativeLibrary.Free lib
            r
        | _ -> myOpenImage "path/to/image"
    | _ -> myOpenImage "path/to/image"

printfn "opened with handle %d" imghandle
