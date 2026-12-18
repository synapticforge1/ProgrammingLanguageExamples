# Rosetta Code: Menu - https://rosettacode.org/wiki/Menu
# Transliterated from main_swift.swift (Rosetta Code has no Mojo solution for a GUI menu). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# D81: a real GTK 3 window under WSLg; libgtk-3 is loaded with std.ffi.OwnedDLHandle and called directly, as the Swift and Vala versions do. Mojo has no global variables, so the "activate" callback writes the chosen number through the address passed as its data argument.
from std.ffi import OwnedDLHandle
from std.memory import alloc, dealloc, Layout, UnsafePointer
from std.time import sleep


def cstr(s: String) -> List[UInt8]:
    var b = List[UInt8](s.as_bytes())
    b.append(0)
    return b^


# data points at a record of two Ints: the address of the "chosen" cell and this item's number
def on_activate(item: Int, data: Int) abi("C"):
    var rec = UnsafePointer[Int, MutAnyOrigin](unsafe_from_address=data)
    var cell = UnsafePointer[Int, MutAnyOrigin](unsafe_from_address=rec[0])
    cell[] = rec[1]


def read_cstr(addr: Int) -> String:
    var p = UnsafePointer[UInt8, MutAnyOrigin](unsafe_from_address=addr)
    var bytes = List[UInt8]()
    var i = 0
    while p[i] != 0:
        bytes.append(p[i])
        i += 1
    return String(unsafe_from_utf8=bytes)


def main() raises:
    var gtk = OwnedDLHandle("libgtk-3.so.0")

    def pump(gtk: OwnedDLHandle):
        while gtk.call["g_main_context_iteration", Int32](0, Int32(0)) != 0:
            pass

    if gtk.call["gtk_init_check", Int32](0, 0) == 0:
        print("no display")
        return

    var labels: List[String] = [
        "1: fee fie", "2: huff and puff", "3: mirror mirror", "4: tick tock", "5: Exit",
    ]
    var window = gtk.call["gtk_window_new", Int](Int32(0))
    gtk.call["gtk_window_set_title"](window, cstr("M E N U").unsafe_ptr())
    gtk.call["gtk_window_set_default_size"](window, Int32(500), Int32(450))
    var bar = gtk.call["gtk_menu_bar_new", Int]()
    var popup = gtk.call["gtk_menu_new", Int]()

    var chosen = alloc(Layout[Int](count=1))
    var cell = chosen.unsafe_ptr()
    cell[unsafe_offset=0] = 0
    var recs = alloc(Layout[Int](count=10))
    var rp = recs.unsafe_ptr()
    var items = List[Int]()
    var signal = cstr("activate")
    for i in range(len(labels)):
        rp[unsafe_offset=2 * i] = Int(cell)
        rp[unsafe_offset=2 * i + 1] = i + 1
        var item = gtk.call["gtk_menu_item_new_with_label", Int](cstr(labels[i]).unsafe_ptr())
        _ = gtk.call["g_signal_connect_data", UInt](
            item, signal.unsafe_ptr(), on_activate, Int(rp) + 16 * i, 0, Int32(0)
        )
        gtk.call["gtk_menu_shell_append"](popup, item)
        items.append(item)
    var top = gtk.call["gtk_menu_item_new_with_label", Int](cstr("M E N U").unsafe_ptr())
    gtk.call["gtk_menu_item_set_submenu"](top, popup)
    gtk.call["gtk_menu_shell_append"](bar, top)
    gtk.call["gtk_container_add"](window, bar)
    gtk.call["gtk_widget_show_all"](window)
    pump(gtk)
    print("Window created: M E N U")

    print("Menu items:", gtk.call["g_list_length", UInt32](gtk.call["gtk_container_get_children", Int](popup)))
    for item in items:
        print(read_cstr(gtk.call["gtk_menu_item_get_label", Int](item)))

    # choose item 3 as the user would: activate it
    gtk.call["gtk_menu_item_activate"](items[2])
    pump(gtk)
    var text = read_cstr(gtk.call["gtk_menu_item_get_label", Int](items[cell[unsafe_offset=0] - 1]))
    print("Menu item invoked:", cell[unsafe_offset=0])
    print("You chose :", String(text[byte=3:]))

    sleep(1.0)
    gtk.call["gtk_widget_destroy"](window)
    pump(gtk)
    print("Window closed")
    dealloc(chosen^)
    dealloc(recs^)
