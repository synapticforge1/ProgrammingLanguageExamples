// Rosetta Code: Call a function in a shared library - https://rosettacode.org/wiki/Call_a_function_in_a_shared_library
// Transliterated from main_c.c (Rosetta Code has no Vala solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// verify passes no --pkg flags, so dlopen and dlsym are bound here by hand instead of using GModule.
[CCode (cname = "dlopen", cheader_filename = "dlfcn.h")]
extern void* dlopen (string? filename, int flags);
[CCode (cname = "dlsym", cheader_filename = "dlfcn.h")]
extern void* dlsym (void* handle, string name);
[CCode (cname = "dlclose", cheader_filename = "dlfcn.h")]
extern int dlclose (void* handle);

[CCode (has_target = false)]
delegate int OpenImageFn (string path);

int handle = 0;

int my_open_image (string path) {
	stderr.printf ("internal openimage opens %s...\n", path);
	return handle++;
}

void main () {
	string? dir = Environment.get_variable ("EXAMPLE_BUILD_DIR");
	if (dir == null) {
		dir = ".";
	}
	int imghandle;
	void* imglib = dlopen (Path.build_filename (dir, "libfakeimglib.so"), 1 /* RTLD_LAZY */);
	if (imglib != null) {
		void* sym = dlsym (imglib, "openimage");
		if (sym != null) {
			OpenImageFn open_image = (OpenImageFn) sym;
			imghandle = open_image ("path/to/image");
		} else {
			imghandle = my_open_image ("path/to/image");
		}
		dlclose (imglib);
	} else {
		// Either fakeimglib or openimage() is missing.
		imghandle = my_open_image ("path/to/image");
	}
	print ("opened with handle %d\n", imghandle);
}
