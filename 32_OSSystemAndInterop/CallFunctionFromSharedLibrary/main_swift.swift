// Rosetta Code: Call a function in a shared library - https://rosettacode.org/wiki/Call_a_function_in_a_shared_library
// Transliterated from main_c.c (Rosetta Code has no Swift solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import Foundation

typealias OpenImageFn = @convention(c) (UnsafePointer<CChar>) -> Int32

var handle: Int32 = 0

func myOpenImage(_ path: String) -> Int32 {
    FileHandle.standardError.write("internal openimage opens \(path)...\n".data(using: .utf8)!)
    defer { handle += 1 }
    return handle
}

let dir = ProcessInfo.processInfo.environment["EXAMPLE_BUILD_DIR"] ?? "."
let imglib = dlopen("\(dir)/libfakeimglib.so", RTLD_LAZY)
var imghandle: Int32
if let imglib = imglib {
    if let sym = dlsym(imglib, "openimage") {
        let openimage = unsafeBitCast(sym, to: OpenImageFn.self)
        imghandle = openimage("path/to/image")
    } else {
        imghandle = myOpenImage("path/to/image")
    }
    dlclose(imglib)
} else {
    // Either fakeimglib or openimage() is missing.
    imghandle = myOpenImage("path/to/image")
}
print("opened with handle \(imghandle)")
