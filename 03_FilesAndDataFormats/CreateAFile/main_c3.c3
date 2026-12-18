// Rosetta Code: Create a file - https://rosettacode.org/wiki/Create_a_file
// Based on the Rosetta Code C3 solution (GFDL 1.3), extended to work in work_c3/ and skip the root (D82); removal retries (Windows can briefly hold a deleted file). See ATTRIBUTION.md.
module rosettacode;

import std::io, std::os, std::io::file, std::io::path, std::thread;

// Windows can briefly hold a deleted file, so removal retries.
fn void remove_work()
{
	for (int i = 0; i < 50; i++)
	{
		(void)file::delete("work_c3/output.txt");
		(void)path::rmdir("work_c3/docs");
		(void)path::rmdir("work_c3");
		if (!file::is_dir("work_c3")) return;
		thread::sleep_ms(20);
	}
}

fn int main(String[] args)
{
	// start from a fresh work folder
	remove_work();
	if (catch err = path::mkdir("work_c3", true))
	{
		io::eprintfn("%s", err);
		os::exit(1);
	}
	if (catch err = path::mkdir("work_c3/docs"))
	{
		io::eprintfn("%s", err);
		os::exit(1);
	}
	io::printn("docs successfully created");

	File? file = file::open("work_c3/output.txt", "w");
	if (catch err = file)
	{
		io::eprintfn("%s", err);
		os::exit(1);
	}
	(void)file.close(); // cast to void to ignore errors.
	io::printn("output.txt successfully created");

	io::printn("Filesystem root skipped (D82): creating files there needs administrator rights");
	remove_work();
	return 0;
}
