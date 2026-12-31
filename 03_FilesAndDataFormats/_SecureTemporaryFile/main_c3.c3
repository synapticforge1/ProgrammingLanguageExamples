// Rosetta Code: Secure temporary file - https://rosettacode.org/wiki/Secure_temporary_file
// Transliterated from main_c.c (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// C3 has no mkstemp: the file is opened with fopen mode "w+x" (exclusive create) under a random name in the temp folder, and a name collision picks a new name.
module securetemporaryfile;

import std::io, std::os, std::io::file, std::io::path, std::math::random;

fn int main(String[] args)
{
	Path? tmp = path::temp_directory(tmem);
	if (catch err = tmp)
	{
		io::eprintfn("%s", err);
		os::exit(1);
	}
	String name;
	File? opened;
	// Note (macOS): the mode "wx+" opens the file for writing only there; "w+x" is the standard spelling.
	for (int i = 0; i < 100; i++)
	{
		name = string::tformat("%s/example_%08x.tmp", (String)tmp, rand(0x7fffffff));
		opened = file::open(name, "w+x");
		if (try opened) break;
	}
	if (catch err = opened)
	{
		io::eprintfn("%s", err);
		os::exit(1);
	}
	File f = opened;
	io::printfn("Temporary file created exclusively - Exists: %s", file::exists(name));

	String text = "Hello, temporary file";
	(void)f.write(text);
	(void)f.seek(0);
	char[64] buf;
	sz n = f.read(&buf)!!;
	io::printfn("Wrote and read back: %s", (String)buf[:n]);
	(void)f.close();

	(void)file::delete(name);
	io::printfn("Cleanup Check - Exists: %s", file::exists(name));
	return 0;
}
