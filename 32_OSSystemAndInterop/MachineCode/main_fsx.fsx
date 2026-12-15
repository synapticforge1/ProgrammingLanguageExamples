// Rosetta Code: Machine code - https://rosettacode.org/wiki/Machine_code
// Transliterated from main_c.c (Rosetta Code has no F# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
open System
open System.Runtime.InteropServices

[<DllImport("kernel32.dll")>]
extern nativeint VirtualAlloc(nativeint addr, unativeint size, uint32 allocType, uint32 protect)

[<DllImport("kernel32.dll")>]
extern bool VirtualFree(nativeint addr, unativeint size, uint32 freeType)

[<UnmanagedFunctionPointer(CallingConvention.Winapi)>]
type AddFunc = delegate of int * int -> int

// mov eax, ecx ; add eax, edx ; ret   (Windows x64: arguments in ECX, EDX)
let code = [| 0x89uy; 0xC8uy; 0x01uy; 0xD0uy; 0xC3uy |]
// MEM_COMMIT|MEM_RESERVE, PAGE_EXECUTE_READWRITE
let buf = VirtualAlloc(0n, unativeint code.Length, 0x1000u ||| 0x2000u, 0x40u)
if buf = 0n then failwith "VirtualAlloc failed"
Marshal.Copy(code, 0, buf, code.Length)
let f = Marshal.GetDelegateForFunctionPointer<AddFunc>(buf)
let c = f.Invoke(7, 12)
VirtualFree(buf, 0un, 0x8000u) |> ignore // MEM_RELEASE
Console.WriteLine(c)
