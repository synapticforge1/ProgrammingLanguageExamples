// Rosetta Code: Rename a file - https://rosettacode.org/wiki/Rename_a_file
// Transliterated from main_c.c (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Changed (D82): works in a fresh work_c3/ copy of docs/ (removed at the end) so the folder stays unchanged, and skips the filesystem root (needs administrator rights). Windows can briefly lock a just-written directory, so a failed rename is retried. Removal of the work folder is retried too (Windows can briefly hold a deleted file).
import std::io;
import std::io::file;
import std::io::path;
import std::thread;
import libc;

extern fn CInt c_rename(ZString from, ZString to) @cname("rename");

fn bool rename_to(String from, String to)
{
	for (int attempt = 0; attempt < 100; attempt++)
	{
		if (c_rename((ZString)from.ptr, (ZString)to.ptr) == 0) return true;
		thread::sleep_ms(20)!!;
	}
	return false;
}

// Remove the work folder, retrying while it is still there (Windows can briefly hold a deleted file).
fn void remove_work()
{
	for (int attempt = 0; attempt < 50; attempt++)
	{
		if (!file::exists("work_c3")) return;
		@pool() { (void)path::rmtree(path::tnew("work_c3")!!); };
		if (!file::exists("work_c3")) return;
		thread::sleep_ms(20)!!;
	}
	io::printn("cannot remove work_c3");
	libc::exit(1);
}

fn void main()
{
	remove_work();
	path::mkdir("work_c3/docs", true)!!;
	file::save("work_c3/docs/input.txt", file::load_temp("docs/input.txt")!!)!!;

	if (rename_to("work_c3/docs/input.txt", "work_c3/docs/output.txt")) io::printn("Renamed docs/input.txt to docs/output.txt");
	if (rename_to("work_c3/docs", "work_c3/mydocs")) io::printn("Renamed docs to mydocs");
	io::printfn("mydocs/output.txt exists: %s", file::exists("work_c3/mydocs/output.txt"));
	remove_work();
	io::printn("Filesystem root: skipped (needs administrator rights)");
}
