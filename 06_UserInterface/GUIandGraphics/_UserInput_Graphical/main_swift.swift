// Rosetta Code: User input/Graphical - https://rosettacode.org/wiki/User_input/Graphical
// Transliterated from main_vala.vala (Rosetta Code has no Swift solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// GTK 3 window (D67; runs in WSL through WSLg). The build has no GTK module, so the GTK library that WSL ships is
// loaded with dlopen and its functions are called through C function pointers. The window follows the RC C solution
// (a string entry, a spin button for 75000 and an Ok button). The program fills the fields itself, reads them
// back and closes the window after about one second.
import Glibc

typealias W = UnsafeMutableRawPointer
typealias New0 = @convention(c) () -> W
typealias New1 = @convention(c) (Int32) -> W
typealias New2 = @convention(c) (Int32, Int32) -> W
typealias NewStr = @convention(c) (UnsafePointer<CChar>) -> W
typealias NewRange = @convention(c) (Double, Double, Double) -> W
typealias Act1 = @convention(c) (W) -> Void
typealias Act2 = @convention(c) (W, W) -> Void
typealias ActStr = @convention(c) (W, UnsafePointer<CChar>) -> Void
typealias ActDouble = @convention(c) (W, Double) -> Void
typealias Pack = @convention(c) (W, W, Int32, Int32, UInt32) -> Void
typealias GetStr = @convention(c) (W) -> UnsafePointer<CChar>
typealias GetDouble = @convention(c) (W) -> Double
typealias Query = @convention(c) () -> Int32
typealias Step = @convention(c) (Int32) -> Int32
typealias Init = @convention(c) (UnsafeMutableRawPointer?, UnsafeMutableRawPointer?) -> Int32

guard let gtk = dlopen("libgtk-3.so.0", RTLD_NOW) else {
    print("GTK not available")
    exit(0)
}
func sym<T>(_ name: String, _ type: T.Type) -> T {
    return unsafeBitCast(dlsym(gtk, name), to: T.self)
}

let gtkInitCheck = sym("gtk_init_check", Init.self)
let windowNew = sym("gtk_window_new", New1.self)
let setTitle = sym("gtk_window_set_title", ActStr.self)
let labelNew = sym("gtk_label_new", NewStr.self)
let entryNew = sym("gtk_entry_new", New0.self)
let spinNew = sym("gtk_spin_button_new_with_range", NewRange.self)
let buttonNew = sym("gtk_button_new_with_label", NewStr.self)
let boxNew = sym("gtk_box_new", New2.self)
let pack = sym("gtk_box_pack_start", Pack.self)
let add = sym("gtk_container_add", Act2.self)
let showAll = sym("gtk_widget_show_all", Act1.self)
let destroy = sym("gtk_widget_destroy", Act1.self)
let entrySetText = sym("gtk_entry_set_text", ActStr.self)
let entryGetText = sym("gtk_entry_get_text", GetStr.self)
let spinSetValue = sym("gtk_spin_button_set_value", ActDouble.self)
let spinGetValue = sym("gtk_spin_button_get_value", GetDouble.self)
let pending = sym("gtk_events_pending", Query.self)
let iterate = sym("gtk_main_iteration_do", Step.self)

if gtkInitCheck(nil, nil) == 0 {
    print("No display")
    exit(0)
}

let win = windowNew(0)
setTitle(win, "Insert values")
let entryL = labelNew("Insert a string")
let spinL = labelNew("Insert 75000")
let entry = entryNew()
let spin = spinNew(0, 80000, 1)
let okbutton = buttonNew("Ok")
let hbox0 = boxNew(0, 1)
let hbox1 = boxNew(0, 1)
let vbox = boxNew(1, 1)
pack(hbox0, entryL, 1, 1, 0)
pack(hbox0, entry, 1, 1, 0)
pack(hbox1, spinL, 1, 1, 0)
pack(hbox1, spin, 1, 1, 0)
pack(vbox, hbox0, 1, 1, 0)
pack(vbox, hbox1, 1, 1, 0)
pack(vbox, okbutton, 1, 1, 0)
add(win, vbox)
showAll(win)
print("Window created")

// The program fills the controls itself (no human at the keyboard).
entrySetText(entry, "Hello, World")
spinSetValue(spin, 75000)

// Keep the window on screen and serviced for about one second.
var start = timespec()
clock_gettime(CLOCK_MONOTONIC, &start)
func elapsedMs() -> Int {
    var now = timespec()
    clock_gettime(CLOCK_MONOTONIC, &now)
    return (now.tv_sec - start.tv_sec) * 1000 + (now.tv_nsec - start.tv_nsec) / 1_000_000
}
while elapsedMs() < 1000 {
    while pending() != 0 {
        _ = iterate(0)
    }
    usleep(20000)
}

// Read the controls back.
print("String entered: \(String(cString: entryGetText(entry)))")
print("Integer entered: \(Int(spinGetValue(spin)))")

destroy(win)
print("Window closed")
