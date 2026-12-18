# Rosetta Code: User input/Graphical - https://rosettacode.org/wiki/User_input/Graphical
# Transliterated from main_swift.swift (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# GTK 3 window (D67, D81; runs in WSL through WSLg). The GTK library that WSL ships is loaded with
# std.ffi.OwnedDLHandle and its functions are called directly. The window follows the RC C solution (a string entry,
# a spin button for 75000 and an Ok button). The program fills the fields itself, reads them back and closes the
# window after about one second.
from std.ffi import OwnedDLHandle
from std.memory import UnsafePointer
from std.time import perf_counter_ns, sleep


def cstr(s: String) -> List[UInt8]:
    var b = List[UInt8](s.as_bytes())
    b.append(0)
    return b^


def main() raises:
    var gtk: OwnedDLHandle
    try:
        gtk = OwnedDLHandle("libgtk-3.so.0")
    except:
        print("GTK not available")
        return

    if gtk.call["gtk_init_check", Int32](Int(0), Int(0)) == 0:
        print("No display")
        return

    var win = gtk.call["gtk_window_new", Int](Int32(0))
    var title = cstr("Insert values")
    gtk.call["gtk_window_set_title"](win, title.unsafe_ptr())
    var s1 = cstr("Insert a string")
    var s2 = cstr("Insert 75000")
    var s3 = cstr("Ok")
    var entry_l = gtk.call["gtk_label_new", Int](s1.unsafe_ptr())
    var spin_l = gtk.call["gtk_label_new", Int](s2.unsafe_ptr())
    var entry = gtk.call["gtk_entry_new", Int]()
    var spin = gtk.call["gtk_spin_button_new_with_range", Int](Float64(0), Float64(80000), Float64(1))
    var okbutton = gtk.call["gtk_button_new_with_label", Int](s3.unsafe_ptr())
    var hbox0 = gtk.call["gtk_box_new", Int](Int32(0), Int32(1))
    var hbox1 = gtk.call["gtk_box_new", Int](Int32(0), Int32(1))
    var vbox = gtk.call["gtk_box_new", Int](Int32(1), Int32(1))
    gtk.call["gtk_box_pack_start"](hbox0, entry_l, Int32(1), Int32(1), UInt32(0))
    gtk.call["gtk_box_pack_start"](hbox0, entry, Int32(1), Int32(1), UInt32(0))
    gtk.call["gtk_box_pack_start"](hbox1, spin_l, Int32(1), Int32(1), UInt32(0))
    gtk.call["gtk_box_pack_start"](hbox1, spin, Int32(1), Int32(1), UInt32(0))
    gtk.call["gtk_box_pack_start"](vbox, hbox0, Int32(1), Int32(1), UInt32(0))
    gtk.call["gtk_box_pack_start"](vbox, hbox1, Int32(1), Int32(1), UInt32(0))
    gtk.call["gtk_box_pack_start"](vbox, okbutton, Int32(1), Int32(1), UInt32(0))
    gtk.call["gtk_container_add"](win, vbox)
    gtk.call["gtk_widget_show_all"](win)
    print("Window created")

    # The program fills the controls itself (no human at the keyboard).
    var text = cstr("Hello, World")
    gtk.call["gtk_entry_set_text"](entry, text.unsafe_ptr())
    gtk.call["gtk_spin_button_set_value"](spin, Float64(75000))

    # Keep the window on screen and serviced for about one second.
    var start = perf_counter_ns()
    while perf_counter_ns() - start < 1_000_000_000:
        while gtk.call["gtk_events_pending", Int32]() != 0:
            _ = gtk.call["gtk_main_iteration_do", Int32](Int32(0))
        sleep(0.02)

    # Read the controls back.
    var p = gtk.call["gtk_entry_get_text", UnsafePointer[UInt8, MutAnyOrigin]](entry)
    var bytes = List[UInt8]()
    var i = 0
    while p[i] != 0:
        bytes.append(p[i])
        i += 1
    print("String entered:", String(unsafe_from_utf8=bytes))
    print("Integer entered:", Int(gtk.call["gtk_spin_button_get_value", Float64](spin)))

    gtk.call["gtk_widget_destroy"](win)
    print("Window closed")
