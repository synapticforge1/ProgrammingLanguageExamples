/* Rosetta Code: Menu - https://rosettacode.org/wiki/Menu
 * Written for this collection from the task description (D67: a real GTK 3 window under WSLg, with libgtk-3 loaded by dlopen because the GTK headers are not installed; the Rosetta Code Menu solutions are console menus). Task text: GFDL 1.3. See ATTRIBUTION.md. */

[CCode (has_target = false)] delegate int InitCheckFn (void* argc, void* argv);
[CCode (has_target = false)] delegate void* WindowNewFn (int type);
[CCode (has_target = false)] delegate void SetTitleFn (void* w, string title);
[CCode (has_target = false)] delegate void SetSizeFn (void* w, int a, int b);
[CCode (has_target = false)] delegate void* NewFn ();
[CCode (has_target = false)] delegate void* NewLabelFn (string label);
[CCode (has_target = false)] delegate void TwoFn (void* a, void* b);
[CCode (has_target = false)] delegate unowned string? GetLabelFn (void* item);
[CCode (has_target = false)] delegate void OneFn (void* a);
[CCode (has_target = false)] delegate void* OnePtrFn (void* a);
[CCode (has_target = false)] delegate uint LengthFn (void* list);
[CCode (has_target = false)] delegate void ActivateCb (void* item, void* data);
[CCode (has_target = false)] delegate ulong ConnectFn (void* inst, string signal, ActivateCb cb, void* data, void* destroy, int flags);
[CCode (has_target = false)] delegate int IterationFn (void* context, int may_block);

[CCode (cheader_filename = "dlfcn.h")] extern void* dlopen (string file, int flags);
[CCode (cheader_filename = "dlfcn.h")] extern void* dlsym (void* handle, string name);

int chosen = 0;

void on_activate (void* item, void* data) {
    chosen = (int) (long) data;
}

void* load (void* lib, string name) {
    return dlsym (lib, name);
}

void main () {
    void* gtk = dlopen ("libgtk-3.so.0", 2);
    InitCheckFn init_check = (InitCheckFn) load (gtk, "gtk_init_check");
    WindowNewFn window_new = (WindowNewFn) load (gtk, "gtk_window_new");
    SetTitleFn set_title = (SetTitleFn) load (gtk, "gtk_window_set_title");
    SetSizeFn set_size = (SetSizeFn) load (gtk, "gtk_window_set_default_size");
    NewFn menu_bar_new = (NewFn) load (gtk, "gtk_menu_bar_new");
    NewFn menu_new = (NewFn) load (gtk, "gtk_menu_new");
    NewLabelFn item_new = (NewLabelFn) load (gtk, "gtk_menu_item_new_with_label");
    TwoFn shell_append = (TwoFn) load (gtk, "gtk_menu_shell_append");
    TwoFn set_submenu = (TwoFn) load (gtk, "gtk_menu_item_set_submenu");
    GetLabelFn get_label = (GetLabelFn) load (gtk, "gtk_menu_item_get_label");
    OneFn activate = (OneFn) load (gtk, "gtk_menu_item_activate");
    TwoFn container_add = (TwoFn) load (gtk, "gtk_container_add");
    OnePtrFn get_children = (OnePtrFn) load (gtk, "gtk_container_get_children");
    LengthFn list_length = (LengthFn) load (gtk, "g_list_length");
    OneFn show_all = (OneFn) load (gtk, "gtk_widget_show_all");
    OneFn destroy = (OneFn) load (gtk, "gtk_widget_destroy");
    ConnectFn connect = (ConnectFn) load (gtk, "g_signal_connect_data");
    IterationFn iteration = (IterationFn) load (gtk, "g_main_context_iteration");

    if (init_check (null, null) == 0) {
        print ("no display\n");
        return;
    }
    string[] labels = { "1: fee fie", "2: huff and puff", "3: mirror mirror", "4: tick tock", "5: Exit" };
    void* window = window_new (0);
    set_title (window, "M E N U");
    set_size (window, 500, 450);
    void* bar = menu_bar_new ();
    void* popup = menu_new ();
    void*[] items = {};
    for (int i = 0; i < 5; i++) {
        void* item = item_new (labels[i]);
        connect (item, "activate", on_activate, (void*) (long) (i + 1), null, 0);
        shell_append (popup, item);
        items += item;
    }
    void* top = item_new ("M E N U");
    set_submenu (top, popup);
    shell_append (bar, top);
    container_add (window, bar);
    show_all (window);
    while (iteration (null, 0) != 0) { }
    print ("Window created: M E N U\n");

    print ("Menu items: %u\n", list_length (get_children (popup)));
    for (int i = 0; i < 5; i++) print ("%s\n", get_label (items[i]));

    /* choose item 3 as the user would: activate it */
    activate (items[2]);
    while (iteration (null, 0) != 0) { }
    string text = get_label (items[chosen - 1]);
    print ("Menu item invoked: %d\n", chosen);
    print ("You chose : %s\n", text.substring (3));

    Thread.usleep (1000000);
    destroy (window);
    while (iteration (null, 0) != 0) { }
    print ("Window closed\n");
}
