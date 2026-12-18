# Rosetta Code: Variable size/Get - https://rosettacode.org/wiki/Variable_size/Get
# Transliterated from main_rs.rs (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# Mojo's own size_of[T]() reports the size of a type. It takes a type, not an expression, so the size of a variable
# is taken from its type via type_of(a); there is no size-of-an-array-literal operator, so the array is a
# Array[Int32, 13].
from std.sys import size_of

def main():
    print("Int8 contains", size_of[Int8](), "bytes.")
    print("Int16 contains", size_of[Int16](), "bytes.")
    print("Int32 contains", size_of[Int32](), "bytes.")
    print("Int64 contains", size_of[Int64](), "bytes.")
    print("UInt8 contains", size_of[UInt8](), "bytes.")
    print("Float32 contains", size_of[Float32](), "bytes.")
    print("Float64 contains", size_of[Float64](), "bytes.")
    print("Int (word-sized) contains", size_of[Int](), "bytes.")
    print("Bool contains", size_of[Bool](), "bytes.")
    print("SIMD[DType.float32, 4] contains", size_of[SIMD[DType.float32, 4]](), "bytes.")
    var a: Int32 = 0
    print("a holds", a)
    print("The variable a occupies", size_of[type_of(a)](), "bytes.")
    print("An Array[Int32, 13] occupies", size_of[Array[Int32, 13]](), "bytes.")
