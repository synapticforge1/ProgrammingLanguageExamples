// Rosetta Code: Remove lines from a file - https://rosettacode.org/wiki/Remove_lines_from_a_file
// Transliterated from main_py.py (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Works in a fresh work_c3/ folder (D82): copies rsc/input_original.txt there, removes 3 lines from line 2, prints before and after, cleans up. Retries removal (Windows can briefly hold a deleted file).
import std::io;
import std::io::file;
import std::io::path;
import std::collections::list;
import std::thread;

// Windows can briefly hold a deleted file: retry the removal up to 50 times, 20 ms apart.
fn void remove_work()
{
	for (int i = 0; i < 50; i++)
	{
		if (file::exists("work_c3")) (void)path::rmtree(path::tnew("work_c3")!!);
		if (!file::exists("work_c3")) return;
		thread::sleep_ms(20)!!;
	}
	unreachable("cannot remove work_c3");
}

fn void remove_lines(String name, String file_name, usz start_line, usz num_lines)
{
	assert(file_name.len > 0 && start_line >= 1 && num_lines >= 1, "Invalid input parameters");
	if (!file::exists(file_name))
	{
		io::printfn("%s does not exist", name);
		return;
	}
	char[] text = file::load_temp(file_name)!!;

	// number of lines: every newline ends one, and a last line may have none
	usz size = 0;
	foreach (i, c : text)
	{
		if (c == '\n' || (usz)i == text.len - 1) size++;
	}
	if (start_line > size)
	{
		io::printn("The starting line is beyond the length of the file");
		return;
	}
	usz n = num_lines;
	if (start_line + num_lines - 1 > size)
	{
		io::printn("Attempting to remove some lines which are beyond the end of the file");
		n = size - start_line + 1;
	}

	// byte offsets where the removed range begins and ends
	usz a = text.len;
	usz b = text.len;
	usz count = 1;
	if (start_line == 1) a = 0;
	foreach (i, c : text)
	{
		if (c == '\n')
		{
			count++;
			if (count == start_line) a = (usz)i + 1;
			if (count == start_line + n) b = (usz)i + 1;
		}
	}
	DString kept;
	defer kept.free();
	kept.append((String)text[:a]);
	kept.append((String)text[b..]);
	file::save(file_name, kept.str_view())!!;
}

fn void print_file(String name, String file_name, String message)
{
	if (!file::exists(file_name))
	{
		io::printfn("%s does not exist", name);
		return;
	}
	io::printfn("\nContents of %s %s:", name, message);
	String text = (String)file::load_temp(file_name)!!;
	String[] lines = text.tsplit("\n");
	usz count = lines.len;
	// a final newline leaves an empty last piece: it is not a line
	if (count > 0 && lines[count - 1].len == 0) count--;
	for (usz i = 0; i < count; i++)
	{
		io::printn(lines[i].trim());
	}
}

fn void main()
{
	remove_work();
	path::mkdir("work_c3", true)!!; // create if missing
	file::save("work_c3/input.txt", file::load_temp("rsc/input_original.txt")!!)!!;

	print_file("input.txt", "work_c3/input.txt", "before removal");
	remove_lines("input.txt", "work_c3/input.txt", 2, 3);
	print_file("input.txt", "work_c3/input.txt", "after removal of 3 lines starting from the second");
	remove_work();
}
