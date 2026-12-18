// Rosetta Code: Read a specific line from a file - https://rosettacode.org/wiki/Read_a_specific_line_from_a_file
// Transliterated from main_py.py (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std::io;
import std::io::file;

fn void main()
{
	char[]? data = file::load_temp("rsc/input.txt");
	if (catch data)
	{
		io::printn("File 'input.txt' not found.");
		return;
	}
	String text = (String)data;

	// lines as Python's readlines() counts them: empty lines count, a final newline adds none
	String[] lines = text.tsplit("\n");
	usz count = lines.len;
	if (count > 0 && lines[count - 1].len == 0) count--;
	if (count < 7)
	{
		io::printfn("There are only %d lines in the file", (int)count);
		return;
	}
	String line7 = lines[6].trim();
	if (line7.len == 0)
	{
		io::printn("The seventh line is empty");
	}
	else
	{
		io::printfn("The seventh line is : %s", line7);
	}
}
