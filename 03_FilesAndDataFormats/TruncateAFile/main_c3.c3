// Rosetta Code: Truncate a file - https://rosettacode.org/wiki/Truncate_a_file
// Transliterated from main_go.go (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// C3's std::io has no truncate call, so the first bytes are loaded and saved back, one of the methods the task allows.
module truncate_a_file;

import std::io, std::io::file, std::io::path, std::thread, std::os;

fn void truncate_file(String name, long new_size)
{
	if (!file::is_file(name))
	{
		io::printn("File not found");
		return;
	}
	long size = file::get_size(name)!!;
	if (new_size >= size)
	{
		io::printn("Requested file size isn't less than existing size");
		return;
	}
	char[] data = file::load_temp(name)!!;
	file::save(name, data[:new_size])!!;
	io::printfn("Truncated test.txt to %d bytes", new_size);
}

// retries removal (Windows can briefly hold a deleted file)
fn void remove_work()
{
	for (int i = 0; i < 50; i++)
	{
		(void)file::delete("work_c3/test.txt");
		(void)path::rmdir("work_c3");
		if (!path::exists(path::tnew("work_c3")!!)) return;
		(void)thread::sleep_ms(20);
	}
	io::eprintn("cannot remove work_c3");
	os::exit(1);
}

fn int main(String[] args)
{
	remove_work();
	(void)path::mkdir("work_c3");
	String test = "work_c3/test.txt";
	file::save(test, file::load_temp("rsc/test.txt")!!)!!;
	io::printfn("before: test.txt has %d bytes", file::get_size(test)!!);
	truncate_file(test, 10);
	io::printfn("after: test.txt has %d bytes: %s", file::get_size(test)!!, (String)file::load_temp(test)!!);
	truncate_file(test, 10);
	truncate_file("work_c3/missing.txt", 5);
	remove_work();
	return 0;
}
