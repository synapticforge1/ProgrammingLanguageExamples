// Rosetta Code: Read a file line by line - https://rosettacode.org/wiki/Read_a_file_line_by_line
// Transliterated from main_py.py (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std::io;
import std::io::file;

fn void main()
{
	File f = file::open("rsc/input.txt", "r")!!;
	defer (void)f.close();
	while (try line = io::treadline(&f))
	{
		io::printn(line.trim());
	}
}
