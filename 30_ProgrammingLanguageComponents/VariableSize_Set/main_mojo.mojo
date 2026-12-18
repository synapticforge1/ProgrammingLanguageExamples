# Rosetta Code: Variable size/Set - https://rosettacode.org/wiki/Variable_size/Set
# Transliterated from main_go.go (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# Mojo sets a variable's size by its type: size_of[T]() reports the real size in bytes.
from std.complex import ComplexFloat32, ComplexFloat64
from std.sys import size_of


def main():
    # Default-sized types: Int is the machine word, Float64 is the default float.
    print("i:", size_of[Int](), "bytes")
    print("r:", size_of[Int32](), "bytes")  # a Unicode code point fits Int32
    print("f:", size_of[Float64](), "bytes")
    print("c:", size_of[ComplexFloat64](), "bytes")
    # Smallest sizes that hold the value 5.
    print("iMin:", size_of[Int8](), "bytes")
    print("rMin:", size_of[UInt8](), "bytes")
    print("fMin:", size_of[Float32](), "bytes")
    print("cMin:", size_of[ComplexFloat32](), "bytes")
    # Chosen widths: fixed-width integers, floats and SIMD vectors.
    print("Int8/16/32/64:", size_of[Int8](), size_of[Int16](), size_of[Int32](), size_of[Int64]())
    print("UInt8/16/32/64:", size_of[UInt8](), size_of[UInt16](), size_of[UInt32](), size_of[UInt64]())
    print("Float16/32/64:", size_of[Float16](), size_of[Float32](), size_of[Float64]())
    print("SIMD[Float32, 4]:", size_of[SIMD[DType.float32, 4]](), "bytes")
    print("SIMD[UInt8, 16]:", size_of[SIMD[DType.uint8, 16]](), "bytes")
