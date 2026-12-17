// Rosetta Code: User input/Graphical - https://rosettacode.org/wiki/User_input/Graphical
// Transliterated from main_c.c (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// GTK 3 window (D67; runs in WSL through WSLg). The build has no GTK headers or vapi, so the GTK library that WSL
// ships is loaded with dlopen and its functions are called through delegates. The window follows the RC C solution
// (a string entry, a spin button for 75000 and an Ok button). The program fills the fields itself, reads them
// back and closes the window after about one second.

[CCode (cname = "dlopen", cheader_filename = "dlfcn.h")]
extern void* dlopen (string file, int flags);
[CCode (cname = "dlsym", cheader_filename = "dlfcn.h")]
extern void* dlsym (void* handle, string name);

[CCode (has_target = false)] delegate void* New0 ();
[CCode (has_target = false)] delegate void* New1 (int a);
[CCode (has_target = false)] delegate void* New2 (int a, int b);
[CCode (has_target = false)] delegate void* NewStr (string s);
[CCode (has_target = false)] delegate void* NewRange (double a, double b, double c);
[CCode (has_target = false)] delegate void Act1 (void* w);
[CCode (has_target = false)] delegate void Act2 (void* w, void* c);
[CCode (has_target = false)] delegate void ActStr (void* w, string s);
[CCode (has_target = false)] delegate void ActDouble (void* w, double v);
[CCode (has_target = false)] delegate void Pack (void* box, void* child, int expand, int fill, uint pad);
[CCode (has_target = false)] delegate unowned string GetStr (void* w);
[CCode (has_target = false)] delegate double GetDouble (void* w);
[CCode (has_target = false)] delegate int Query ();
[CCode (has_target = false)] delegate int Step (int block);
[CCode (has_target = false)] delegate int Init (void* argc, void* argv);

void main () {
	void* gtk = dlopen ("libgtk-3.so.0", 2);
	if (gtk == null) {
		print ("GTK not available\n");
		return;
	}
	var gtk_init_check = (Init) dlsym (gtk, "gtk_init_check");
	var window_new = (New1) dlsym (gtk, "gtk_window_new");
	var set_title = (ActStr) dlsym (gtk, "gtk_window_set_title");
	var label_new = (NewStr) dlsym (gtk, "gtk_label_new");
	var entry_new = (New0) dlsym (gtk, "gtk_entry_new");
	var spin_new = (NewRange) dlsym (gtk, "gtk_spin_button_new_with_range");
	var button_new = (NewStr) dlsym (gtk, "gtk_button_new_with_label");
	var box_new = (New2) dlsym (gtk, "gtk_box_new");
	var pack = (Pack) dlsym (gtk, "gtk_box_pack_start");
	var add = (Act2) dlsym (gtk, "gtk_container_add");
	var show_all = (Act1) dlsym (gtk, "gtk_widget_show_all");
	var destroy = (Act1) dlsym (gtk, "gtk_widget_destroy");
	var entry_set_text = (ActStr) dlsym (gtk, "gtk_entry_set_text");
	var entry_get_text = (GetStr) dlsym (gtk, "gtk_entry_get_text");
	var spin_set_value = (ActDouble) dlsym (gtk, "gtk_spin_button_set_value");
	var spin_get_value = (GetDouble) dlsym (gtk, "gtk_spin_button_get_value");
	var pending = (Query) dlsym (gtk, "gtk_events_pending");
	var iterate = (Step) dlsym (gtk, "gtk_main_iteration_do");

	if (gtk_init_check (null, null) == 0) {
		print ("No display\n");
		return;
	}

	void* win = window_new (0);
	set_title (win, "Insert values");
	void* entry_l = label_new ("Insert a string");
	void* spin_l = label_new ("Insert 75000");
	void* entry = entry_new ();
	void* spin = spin_new (0, 80000, 1);
	void* okbutton = button_new ("Ok");
	void* hbox0 = box_new (0, 1);
	void* hbox1 = box_new (0, 1);
	void* vbox = box_new (1, 1);
	pack (hbox0, entry_l, 1, 1, 0);
	pack (hbox0, entry, 1, 1, 0);
	pack (hbox1, spin_l, 1, 1, 0);
	pack (hbox1, spin, 1, 1, 0);
	pack (vbox, hbox0, 1, 1, 0);
	pack (vbox, hbox1, 1, 1, 0);
	pack (vbox, okbutton, 1, 1, 0);
	add (win, vbox);
	show_all (win);
	print ("Window created\n");

	// The program fills the controls itself (no human at the keyboard).
	entry_set_text (entry, "Hello, World");
	spin_set_value (spin, 75000);

	// Keep the window on screen and serviced for about one second.
	int64 end = get_monotonic_time () + 1000000;
	while (get_monotonic_time () < end) {
		while (pending () != 0) {
			iterate (0);
		}
		Thread.usleep (20000);
	}

	// Read the controls back.
	print ("String entered: %s\n", entry_get_text (entry));
	print ("Integer entered: %d\n", (int) spin_get_value (spin));

	destroy (win);
	print ("Window closed\n");
}
