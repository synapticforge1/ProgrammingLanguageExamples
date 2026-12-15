// Rosetta Code: Machine code - https://rosettacode.org/wiki/Machine_code
// Transliterated from main_c.c (Rosetta Code has no C# solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
using System.Runtime.InteropServices;

// mov eax, ecx ; add eax, edx ; ret   (Windows x64: arguments in ECX, EDX)
byte[] code = { 0x89, 0xC8, 0x01, 0xD0, 0xC3 };
// MEM_COMMIT|MEM_RESERVE, PAGE_EXECUTE_READWRITE
IntPtr buf = Native.VirtualAlloc(IntPtr.Zero, (UIntPtr)code.Length, 0x1000 | 0x2000, 0x40);
if (buf == IntPtr.Zero) throw new InvalidOperationException("VirtualAlloc failed");
Marshal.Copy(code, 0, buf, code.Length);
var f = Marshal.GetDelegateForFunctionPointer<AddFunc>(buf);
int c = f(7, 12);
Native.VirtualFree(buf, UIntPtr.Zero, 0x8000); // MEM_RELEASE
Console.WriteLine(c);

[UnmanagedFunctionPointer(CallingConvention.Winapi)]
delegate int AddFunc(int a, int b);

static class Native
{
    [DllImport("kernel32.dll")]
    public static extern IntPtr VirtualAlloc(IntPtr addr, UIntPtr size, uint allocType, uint protect);
    [DllImport("kernel32.dll")]
    public static extern bool VirtualFree(IntPtr addr, UIntPtr size, uint freeType);
}
