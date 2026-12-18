# Rosetta Code: Call a function in a shared library - https://rosettacode.org/wiki/Call_a_function_in_a_shared_library
# Transliterated from main_py.py (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# Loads libfakeimglib.so from EXAMPLE_BUILD_DIR with std.ffi.OwnedDLHandle (dlopen) and calls openimage by name.
from std.ffi import OwnedDLHandle
from std.os import getenv
from std.sys import stderr


struct FakeImgLib:
    var handle: Int32

    def __init__(out self):
        self.handle = -1

    def openimage(mut self, path: String) -> Int32:
        self.handle += 1
        print("internal openimage opens", path, file=stderr)
        return self.handle


def main() raises:
    var dir = getenv("EXAMPLE_BUILD_DIR", ".")
    var path = List[UInt8](String("path/to/image").as_bytes())
    path.append(0)
    var imghandle: Int32
    try:
        var lib = OwnedDLHandle(dir + "/libfakeimglib.so")
        imghandle = lib.call["openimage", Int32](path.unsafe_ptr())
    except:
        # Either fakeimglib or openimage() is missing.
        var fallback = FakeImgLib()
        imghandle = fallback.openimage("path/to/image")
    print("opened with handle", imghandle)
