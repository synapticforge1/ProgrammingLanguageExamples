// Rosetta Code: Call a function in a shared library - https://rosettacode.org/wiki/Call_a_function_in_a_shared_library
// Adapted from the Rosetta Code C# solution (GFDL 1.3), updated to load the library at run time with NativeLibrary instead of a fixed DllImport (D45). See ATTRIBUTION.md.
using System;
using System.IO;
using System.Runtime.InteropServices;

var dir = Environment.GetEnvironmentVariable("EXAMPLE_BUILD_DIR") ?? ".";
var name = OperatingSystem.IsWindows() ? "fakeimglib.dll" : "libfakeimglib.so";
var handle = -1;

int MyOpenImage(string path)
{
    Console.Error.WriteLine($"internal openimage opens {path}");
    return ++handle;
}

int imghandle;
if (NativeLibrary.TryLoad(Path.Combine(dir, name), out var lib) && NativeLibrary.TryGetExport(lib, "openimage", out var fn))
{
    var openimage = Marshal.GetDelegateForFunctionPointer<OpenImage>(fn);
    imghandle = openimage("path/to/image");
    NativeLibrary.Free(lib);
}
else
{
    // Either fakeimglib or openimage() is missing.
    imghandle = MyOpenImage("path/to/image");
}
Console.WriteLine($"opened with handle {imghandle}");

[UnmanagedFunctionPointer(CallingConvention.Cdecl)]
delegate int OpenImage([MarshalAs(UnmanagedType.LPStr)] string path);
