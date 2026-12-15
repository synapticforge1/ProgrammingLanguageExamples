// Rosetta Code: Machine code - https://rosettacode.org/wiki/Machine_code
// Adapted from the Rosetta Code Swift solution (GFDL 1.3), updated for x64 System V (WSL Linux, D40): the task's own x64 bytes instead of the 32-bit stack code. See ATTRIBUTION.md.
import Foundation

typealias TwoIntsOneInt = @convention(c) (Int32, Int32) -> Int32

// mov eax, edi ; add eax, esi ; ret   (System V x64: arguments in EDI, ESI)
let code = [0x89, 0xF8, 0x01, 0xF0, 0xC3] as [UInt8]

func fudge(x: Int32, y: Int32) -> Int32 {
  let buf = mmap(nil, code.count, PROT_READ|PROT_WRITE|PROT_EXEC, MAP_PRIVATE|MAP_ANON, -1, 0)

  memcpy(buf!, code, code.count)

  let fun = unsafeBitCast(buf!, to: TwoIntsOneInt.self)
  let ret = fun(x, y)

  munmap(buf, code.count)

  return ret
}

print(fudge(x: 7, y: 12))
