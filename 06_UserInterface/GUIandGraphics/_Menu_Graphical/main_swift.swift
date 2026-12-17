// Rosetta Code: Menu - https://rosettacode.org/wiki/Menu
// Written for this collection from the task description (D67: a real GTK 3 window under WSLg, with libgtk-3 loaded by dlopen because Swift has no GTK bindings here; the Rosetta Code Menu solutions are console menus). Task text: GFDL 1.3. See ATTRIBUTION.md.
import Foundation

typealias P = UnsafeMutableRawPointer?
let gtk = dlopen("libgtk-3.so.0", RTLD_NOW)!
func sym<T>(_ name: String, _ type: T.Type) -> T { unsafeBitCast(dlsym(gtk, name)!, to: type) }

let gtkInitCheck = sym("gtk_init_check", (@convention(c) (P, P) -> Int32).self)
let windowNew = sym("gtk_window_new", (@convention(c) (Int32) -> P).self)
let windowSetTitle = sym("gtk_window_set_title", (@convention(c) (P, UnsafePointer<CChar>) -> Void).self)
let windowSetDefaultSize = sym("gtk_window_set_default_size", (@convention(c) (P, Int32, Int32) -> Void).self)
let menuBarNew = sym("gtk_menu_bar_new", (@convention(c) () -> P).self)
let menuNew = sym("gtk_menu_new", (@convention(c) () -> P).self)
let menuItemNewWithLabel = sym("gtk_menu_item_new_with_label", (@convention(c) (UnsafePointer<CChar>) -> P).self)
let menuShellAppend = sym("gtk_menu_shell_append", (@convention(c) (P, P) -> Void).self)
let menuItemSetSubmenu = sym("gtk_menu_item_set_submenu", (@convention(c) (P, P) -> Void).self)
let menuItemGetLabel = sym("gtk_menu_item_get_label", (@convention(c) (P) -> UnsafePointer<CChar>?).self)
let menuItemActivate = sym("gtk_menu_item_activate", (@convention(c) (P) -> Void).self)
let containerAdd = sym("gtk_container_add", (@convention(c) (P, P) -> Void).self)
let containerGetChildren = sym("gtk_container_get_children", (@convention(c) (P) -> P).self)
let listLength = sym("g_list_length", (@convention(c) (P) -> UInt32).self)
let widgetShowAll = sym("gtk_widget_show_all", (@convention(c) (P) -> Void).self)
let widgetDestroy = sym("gtk_widget_destroy", (@convention(c) (P) -> Void).self)
let signalConnect = sym("g_signal_connect_data", (@convention(c) (P, UnsafePointer<CChar>, @convention(c) (P, P) -> Void, P, P, Int32) -> UInt).self)
let mainContextIteration = sym("g_main_context_iteration", (@convention(c) (P, Int32) -> Int32).self)

var chosen = 0
let onActivate: @convention(c) (P, P) -> Void = { _, data in chosen = Int(bitPattern: data) }

func pump() { while mainContextIteration(nil, 0) != 0 {} }

guard gtkInitCheck(nil, nil) != 0 else { print("no display"); exit(1) }
let labels = ["1: fee fie", "2: huff and puff", "3: mirror mirror", "4: tick tock", "5: Exit"]
let window = windowNew(0)
windowSetTitle(window, "M E N U")
windowSetDefaultSize(window, 500, 450)
let bar = menuBarNew()
let popup = menuNew()
var items: [P] = []
for (i, l) in labels.enumerated() {
    let item = menuItemNewWithLabel(l)
    _ = signalConnect(item, "activate", onActivate, UnsafeMutableRawPointer(bitPattern: i + 1), nil, 0)
    menuShellAppend(popup, item)
    items.append(item)
}
let top = menuItemNewWithLabel("M E N U")
menuItemSetSubmenu(top, popup)
menuShellAppend(bar, top)
containerAdd(window, bar)
widgetShowAll(window)
pump()
print("Window created: M E N U")

print("Menu items: \(listLength(containerGetChildren(popup)))")
for item in items { print(String(cString: menuItemGetLabel(item)!)) }

// choose item 3 as the user would: activate it
menuItemActivate(items[2])
pump()
let text = String(cString: menuItemGetLabel(items[chosen - 1])!)
print("Menu item invoked: \(chosen)")
print("You chose : \(text.dropFirst(3))")

Thread.sleep(forTimeInterval: 1.0)
widgetDestroy(window)
pump()
print("Window closed")
