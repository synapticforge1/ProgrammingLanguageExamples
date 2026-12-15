// Rosetta Code: Machine code - https://rosettacode.org/wiki/Machine_code
// Transliterated from main_java.java (Rosetta Code's Kotlin solution is Kotlin/Native for Linux). Task text: GFDL 1.3. See ATTRIBUTION.md.
import java.lang.foreign.*
import java.lang.invoke.MethodHandle

fun main() {
    // mov eax, ecx ; add eax, edx ; ret   (Windows x64: arguments in ECX, EDX)
    val code = byteArrayOf(0x89.toByte(), 0xC8.toByte(), 0x01, 0xD0.toByte(), 0xC3.toByte())
    val linker = Linker.nativeLinker()
    val kernel32 = SymbolLookup.libraryLookup("kernel32", Arena.global())
    val virtualAlloc: MethodHandle = linker.downcallHandle(kernel32.find("VirtualAlloc").orElseThrow(),
        FunctionDescriptor.of(ValueLayout.ADDRESS, ValueLayout.ADDRESS, ValueLayout.JAVA_LONG,
            ValueLayout.JAVA_INT, ValueLayout.JAVA_INT))
    val virtualFree: MethodHandle = linker.downcallHandle(kernel32.find("VirtualFree").orElseThrow(),
        FunctionDescriptor.of(ValueLayout.JAVA_INT, ValueLayout.ADDRESS, ValueLayout.JAVA_LONG,
            ValueLayout.JAVA_INT))
    // MEM_COMMIT|MEM_RESERVE, PAGE_EXECUTE_READWRITE
    val buf = virtualAlloc.invoke(MemorySegment.NULL, code.size.toLong(), 0x1000 or 0x2000, 0x40) as MemorySegment
    check(buf != MemorySegment.NULL) { "VirtualAlloc failed" }
    val mem = buf.reinterpret(code.size.toLong())
    MemorySegment.copy(MemorySegment.ofArray(code), 0L, mem, 0L, code.size.toLong())
    val fn: MethodHandle = linker.downcallHandle(buf,
        FunctionDescriptor.of(ValueLayout.JAVA_INT, ValueLayout.JAVA_INT, ValueLayout.JAVA_INT))
    val c = fn.invoke(7, 12) as Int
    virtualFree.invoke(buf, 0L, 0x8000) // MEM_RELEASE
    println(c)
}
