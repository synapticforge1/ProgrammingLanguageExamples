# Rosetta Code: Machine code - https://rosettacode.org/wiki/Machine_code
# Transliterated from main_swift.swift (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
from std.ffi import external_call

comptime PROT_RWX = 7  # PROT_READ | PROT_WRITE | PROT_EXEC
comptime MAP_PRIVATE_ANON = 0x22  # MAP_PRIVATE | MAP_ANONYMOUS (Linux)

comptime TwoIntsOneInt = def(Int32, Int32) thin abi("C") -> Int32


def fudge(x: Int32, y: Int32) -> Int32:
    # mov eax, edi ; add eax, esi ; ret   (System V x64: arguments in EDI, ESI)
    var code: List[UInt8] = [0x89, 0xF8, 0x01, 0xF0, 0xC3]
    var n = len(code)
    var addr = external_call["mmap", Int](0, n, PROT_RWX, MAP_PRIVATE_ANON, Int32(-1), 0)
    _ = external_call["memcpy", Int](addr, code.unsafe_ptr(), n)
    var slot = addr
    var fun = Pointer(to=slot).unsafe_bitcast[TwoIntsOneInt]()[]
    var ret = fun(x, y)
    _ = external_call["munmap", Int32](addr, n)
    return ret


def main():
    print(fudge(7, 12))
