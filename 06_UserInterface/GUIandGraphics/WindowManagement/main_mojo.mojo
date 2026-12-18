# Rosetta Code: Window management - https://rosettacode.org/wiki/Window_management
# Transliterated from main_c.c (Rosetta Code has no Mojo solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
# /// conda-script
# channels = ["https://conda.modular.com/max", "conda-forge"]
# entrypoint = "mojo ${SCRIPT}"
#
# [dependencies]
# mojo = "==1.2.0"
# /// end-conda-script
# Opens a real GTK 3 window in WSL (WSLg) by loading libgtk-3.so.0 and libgdk-3.so.0 with std.ffi.OwnedDLHandle (D81), then
# hides, shows, minimizes, restores, maximizes, restores, moves and resizes it, printing each read-back as main_c.c does.
# Exempt in verify (D69, as Swift and Vala): WSLg ignores minimize, move and unmaximize, so 5 of the 10 read-backs
# differ there (minimized=false, maximized=true, x=0 y=0, the maximized size): a WSLg limit, not a Mojo one.
from std.ffi import OwnedDLHandle
from std.memory import alloc, dealloc, Layout
from std.time import perf_counter_ns, sleep


def cstr(s: String) -> List[UInt8]:
    var b = List[UInt8](s.as_bytes())
    b.append(0)
    return b^


def tf(b: Bool) -> String:
    if b:
        return "true"
    return "false"


# let GTK handle its pending events for a while (the window manager answers asynchronously)
def pump(gtk: OwnedDLHandle, seconds: Float64):
    var end = Int(perf_counter_ns()) + Int(seconds * 1.0e9)
    while Int(perf_counter_ns()) < end:
        while gtk.call["gtk_events_pending", Int32]() != 0:
            _ = gtk.call["gtk_main_iteration_do", Int32](Int32(0))
        sleep(0.01)


def main() raises:
    var gtk = OwnedDLHandle("libgtk-3.so.0")
    var gdk = OwnedDLHandle("libgdk-3.so.0")
    if gtk.call["gtk_init_check", Int32](Int(0), Int(0)) == 0:
        print("Window creation failed")
        return

    var win = gtk.call["gtk_window_new", Int](Int32(0))
    var title = cstr("Universal Window Manager")
    gtk.call["gtk_window_set_title"](win, title.unsafe_ptr())
    gtk.call["gtk_window_set_default_size"](win, Int32(400), Int32(300))
    gtk.call["gtk_window_move"](win, Int32(0), Int32(0))
    gtk.call["gtk_widget_show"](win)
    pump(gtk, 1.5)
    print("Window created: Universal Window Manager")

    var xs = alloc(Layout[Int32](count=2))
    var p = xs.unsafe_ptr()

    gtk.call["gtk_widget_hide"](win)
    pump(gtk, 0.4)
    print("Window hidden: visible=" + tf(gtk.call["gtk_widget_get_visible", Int32](win) != 0))

    gtk.call["gtk_widget_show"](win)
    pump(gtk, 0.4)
    print("Window shown: visible=" + tf(gtk.call["gtk_widget_get_visible", Int32](win) != 0))

    # GdkWindowState: ICONIFIED = 2, MAXIMIZED = 4
    gtk.call["gtk_window_iconify"](win)
    pump(gtk, 0.8)
    var gw = gtk.call["gtk_widget_get_window", Int](win)
    var st = gdk.call["gdk_window_get_state", Int32](gw)
    print("Window minimized: minimized=" + tf((st & 2) != 0))

    gtk.call["gtk_window_deiconify"](win)
    pump(gtk, 0.8)
    st = gdk.call["gdk_window_get_state", Int32](gw)
    print("Window restored: minimized=" + tf((st & 2) != 0) + " maximized=" + tf((st & 4) != 0))

    gtk.call["gtk_window_maximize"](win)
    pump(gtk, 0.8)
    st = gdk.call["gdk_window_get_state", Int32](gw)
    print("Window maximized: maximized=" + tf((st & 4) != 0))

    gtk.call["gtk_window_unmaximize"](win)
    pump(gtk, 0.8)
    st = gdk.call["gdk_window_get_state", Int32](gw)
    print("Window restored: minimized=" + tf((st & 2) != 0) + " maximized=" + tf((st & 4) != 0))

    gtk.call["gtk_window_move"](win, Int32(100), Int32(80))
    pump(gtk, 0.8)
    gtk.call["gtk_window_get_position"](win, Int(p), Int(p) + 4)
    print("Window moved: x=" + String(p[unsafe_offset=0]) + " y=" + String(p[unsafe_offset=1]))

    gtk.call["gtk_window_resize"](win, Int32(640), Int32(480))
    pump(gtk, 0.8)
    gtk.call["gtk_window_get_size"](win, Int(p), Int(p) + 4)
    print("Window resized: width=" + String(p[unsafe_offset=0]) + " height=" + String(p[unsafe_offset=1]))

    pump(gtk, 1.0)
    gtk.call["gtk_widget_destroy"](win)
    pump(gtk, 0.2)
    print("Window closed: exists=false")
    dealloc(xs^)
