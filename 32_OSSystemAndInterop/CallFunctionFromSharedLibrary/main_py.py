# Rosetta Code: Call a function in a shared library - https://rosettacode.org/wiki/Call_a_function_in_a_shared_library
# Existing Python version from this collection (written before the 18-language conversion). Task text: GFDL 1.3. See ATTRIBUTION.md.
# Changed (D45): loads fakeimglib.dll (or libfakeimglib.so) from EXAMPLE_BUILD_DIR instead of ./fakeimglib.so; added the missing import of sys and os.
import ctypes
import os
import sys
from ctypes import c_int, c_char_p

LIB_NAME = "fakeimglib.dll" if os.name == "nt" else "libfakeimglib.so"
LIB_PATH = os.path.join(os.environ.get("EXAMPLE_BUILD_DIR", "."), LIB_NAME)

class FakeImgLib:
    try:
        lib = ctypes.CDLL(LIB_PATH)
        openimage = lib.openimage
        openimage.argtypes = [c_char_p]
        openimage.restype = c_int
    except (OSError, AttributeError):
        # Either fakeimglib or openimage() is missing.
        handle = -1
        
        @staticmethod
        def openimage(path):
            FakeImgLib.handle += 1
            print(f"internal openimage opens {path}", file=sys.stderr)
            return FakeImgLib.handle

handle = FakeImgLib.openimage(b"path/to/image")
print(f"opened with handle {handle}")
