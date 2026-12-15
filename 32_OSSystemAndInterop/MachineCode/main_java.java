// Rosetta Code: Machine code - https://rosettacode.org/wiki/Machine_code
// Transliterated from main_c.c (Rosetta Code has no Java solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import java.lang.foreign.*;
import java.lang.invoke.MethodHandle;

public class Main {
    public static void main(String[] args) throws Throwable {
        // mov eax, ecx ; add eax, edx ; ret   (Windows x64: arguments in ECX, EDX)
        byte[] code = {(byte) 0x89, (byte) 0xC8, (byte) 0x01, (byte) 0xD0, (byte) 0xC3};
        Linker linker = Linker.nativeLinker();
        SymbolLookup kernel32 = SymbolLookup.libraryLookup("kernel32", Arena.global());
        MethodHandle virtualAlloc = linker.downcallHandle(kernel32.find("VirtualAlloc").orElseThrow(),
            FunctionDescriptor.of(ValueLayout.ADDRESS, ValueLayout.ADDRESS, ValueLayout.JAVA_LONG,
                ValueLayout.JAVA_INT, ValueLayout.JAVA_INT));
        MethodHandle virtualFree = linker.downcallHandle(kernel32.find("VirtualFree").orElseThrow(),
            FunctionDescriptor.of(ValueLayout.JAVA_INT, ValueLayout.ADDRESS, ValueLayout.JAVA_LONG,
                ValueLayout.JAVA_INT));
        // MEM_COMMIT|MEM_RESERVE, PAGE_EXECUTE_READWRITE
        MemorySegment buf = (MemorySegment) virtualAlloc.invoke(MemorySegment.NULL, (long) code.length, 0x1000 | 0x2000, 0x40);
        if (buf.equals(MemorySegment.NULL)) throw new IllegalStateException("VirtualAlloc failed");
        MemorySegment mem = buf.reinterpret(code.length);
        MemorySegment.copy(MemorySegment.ofArray(code), 0, mem, 0, code.length);
        MethodHandle fn = linker.downcallHandle(buf,
            FunctionDescriptor.of(ValueLayout.JAVA_INT, ValueLayout.JAVA_INT, ValueLayout.JAVA_INT));
        int c = (int) fn.invoke(7, 12);
        int ignored = (int) virtualFree.invoke(buf, 0L, 0x8000); // MEM_RELEASE
        System.out.println(c);
    }
}
