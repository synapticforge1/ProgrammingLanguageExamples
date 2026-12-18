// Rosetta Code: Write float arrays to a text file - https://rosettacode.org/wiki/Write_float_arrays_to_a_text_file
// Transliterated from main_c.c (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Works in work_c3/ (D82); removal retries (Windows can briefly hold a deleted file).
module rosettacode;

import std::io, std::os, std::io::file, std::io::path, std::thread, std::math;

// Windows can briefly hold a deleted file, so removal retries.
fn void remove_work()
{
	for (int i = 0; i < 50; i++)
	{
		(void)file::delete("work_c3/sqrt.dat");
		(void)path::rmdir("work_c3");
		if (!file::is_dir("work_c3")) return;
		thread::sleep_ms(20);
	}
}

fn int main(String[] args)
{
	remove_work();
	if (catch err = path::mkdir("work_c3", true))
	{
		io::eprintfn("%s", err);
		os::exit(1);
	}

	double[4] x = { 1, 2, 3, 1e11 };
	File? f = file::open("work_c3/sqrt.dat", "w");
	if (catch err = f)
	{
		io::eprintfn("%s", err);
		os::exit(1);
	}
	foreach (v : x)
	{
		io::fprintf(&f, "%.3g\t%.5g\n", v, math::sqrt(v))!!;
	}
	(void)f.close();

	// check: read the file back and print it
	String back = (String)file::load_temp("work_c3/sqrt.dat")!!;
	io::print(back);
	remove_work();
	return 0;
}
