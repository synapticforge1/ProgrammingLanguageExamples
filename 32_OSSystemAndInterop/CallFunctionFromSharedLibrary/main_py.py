import ctypes
from ctypes import c_int, c_char_p

class FakeImgLib:
    try:
        lib = ctypes.CDLL('./fakeimglib.so')
        openimage = lib.openimage
        openimage.argtypes = [c_char_p]
        openimage.restype = c_int
    except OSError:
        # Either fakeimglib or openimage() is missing.
        handle = -1
        
        @staticmethod
        def openimage(path):
            FakeImgLib.handle += 1
            print(f"internal openimage opens {path}", file=sys.stderr)
            return FakeImgLib.handle

handle = FakeImgLib.openimage(b"path/to/image")
print(f"opened with handle {handle}")

