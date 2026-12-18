// Rosetta Code: Write entire file - https://rosettacode.org/wiki/Write_entire_file
// Adapted from the Rosetta Code Odin solution (GFDL 1.3), updated for the current core:os API and the shared test data. See ATTRIBUTION.md.
// Changed (D82): works in a fresh work_odin/ folder and removes it at the end, so the example folder stays unchanged. Retries removal (Windows can briefly hold a deleted file).
package main

import "core:fmt"
import "core:os"
import "core:time"

// Remove the work folder, retrying while it still exists (Windows can briefly hold a deleted file).
remove_work :: proc() {
    for _ in 0..<50 {
        os.remove("work_odin/filename.txt")
        os.remove("work_odin")
        if !os.exists("work_odin") { return }
        time.sleep(20 * time.Millisecond)
    }
    fmt.println("cannot remove work_odin")
    os.exit(1)
}


main :: proc() {

    remove_work()
    os.make_directory("work_odin")

    dummy := "Old content, longer than the new text."
    // Returns an error
    write := os.write_entire_file_from_bytes("work_odin/filename.txt",transmute([]u8)(dummy))
    if (write!=nil){
        fmt.println("err")
    }
    fmt.printfln("wrote filename.txt (%d bytes)", len(dummy))

    dummy = "Sample text."
    write2 := os.write_entire_file_from_bytes("work_odin/filename.txt",transmute([]u8)(dummy))

    // If error than do something
    if (write2!=nil){
        fmt.println("err")
    }
    fmt.printfln("overwrote filename.txt (%d bytes)", len(dummy))

    data, _ := os.read_entire_file_from_path("work_odin/filename.txt", context.allocator)
    fmt.printfln("read back: %s", string(data))

    remove_work()
}
