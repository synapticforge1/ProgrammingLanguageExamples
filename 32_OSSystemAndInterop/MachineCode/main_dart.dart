// Rosetta Code: Machine code - https://rosettacode.org/wiki/Machine_code
// Transliterated from main_c.c (Rosetta Code has no Dart solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import 'dart:ffi';

typedef VirtualAllocC = Pointer<Uint8> Function(Pointer<Void>, IntPtr, Uint32, Uint32);
typedef VirtualAllocD = Pointer<Uint8> Function(Pointer<Void>, int, int, int);
typedef VirtualFreeC = Int32 Function(Pointer<Uint8>, IntPtr, Uint32);
typedef VirtualFreeD = int Function(Pointer<Uint8>, int, int);
typedef AddC = Int32 Function(Int32, Int32);
typedef AddD = int Function(int, int);

void main() {
  // mov eax, ecx ; add eax, edx ; ret   (Windows x64: arguments in ECX, EDX)
  final code = [0x89, 0xC8, 0x01, 0xD0, 0xC3];
  final k32 = DynamicLibrary.open('kernel32.dll');
  final virtualAlloc = k32.lookupFunction<VirtualAllocC, VirtualAllocD>('VirtualAlloc');
  final virtualFree = k32.lookupFunction<VirtualFreeC, VirtualFreeD>('VirtualFree');
  // MEM_COMMIT|MEM_RESERVE, PAGE_EXECUTE_READWRITE
  final buf = virtualAlloc(nullptr, code.length, 0x1000 | 0x2000, 0x40);
  if (buf == nullptr) throw StateError('VirtualAlloc failed');
  buf.asTypedList(code.length).setAll(0, code);
  final add = buf.cast<NativeFunction<AddC>>().asFunction<AddD>();
  final c = add(7, 12);
  virtualFree(buf, 0, 0x8000); // MEM_RELEASE
  print(c);
}
