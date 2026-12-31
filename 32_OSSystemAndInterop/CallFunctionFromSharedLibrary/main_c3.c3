// Rosetta Code: Call a function in a shared library - https://rosettacode.org/wiki/Call_a_function_in_a_shared_library
// Transliterated from main_c.c (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
module main;
import std::io;
import std::os::env;

// Windows: LoadLibraryA / GetProcAddress from kernel32. Elsewhere: dlopen / dlsym (D85).
extern fn void* load_library(ZString name) @cname("LoadLibraryA") @feat(WIN32);
extern fn void* getproc(void* lib, ZString name) @cname("GetProcAddress") @feat(WIN32);
extern fn void* dlopen(ZString name, CInt mode) @feat(!WIN32);
extern fn void* getproc(void* lib, ZString name) @cname("dlsym") @feat(!WIN32);

const String LIB_NAME @feat(WIN32) = "fakeimglib.dll";
const String LIB_NAME @feat(!WIN32) = "libfakeimglib.so";

fn void* loadlib(ZString name) @feat(WIN32) => load_library(name);
fn void* loadlib(ZString name) @feat(!WIN32) => dlopen(name, 1); // RTLD_LAZY

alias OpenImageFn = fn int(ZString);

int handle = -1;

fn int my_open_image(String path)
{
	io::eprintfn("internal openimage opens %s", path);
	handle++;
	return handle;
}

fn int main()
{
	String dir = ".";
	String? e = env::tget_var("EXAMPLE_BUILD_DIR");
	if (try e) dir = e;
	String path = string::tformat("%s/%s", dir, LIB_NAME);

	int imghandle;
	void* lib = loadlib(path.zstr_tcopy());
	if (lib)
	{
		void* sym = getproc(lib, "openimage");
		if (sym)
		{
			OpenImageFn open_image = (OpenImageFn)sym;
			imghandle = open_image("path/to/image");
		}
		else
		{
			imghandle = my_open_image("path/to/image");
		}
	}
	else
	{
		// Either fakeimglib or openimage() is missing.
		imghandle = my_open_image("path/to/image");
	}
	io::printfn("opened with handle %d", imghandle);
	return 0;
}
