// Rosetta Code: Take notes on the command line - https://rosettacode.org/wiki/Take_notes_on_the_command_line
// Transliterated from main_py.py (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std::io;
import std::io::file;
import std::time;

fn void main(String[] args)
{
	if (args.len == 1)
	{
		if (file::is_file("notes.txt"))
		{
			String text = (String)file::load_temp("notes.txt")!!;
			io::print(text);
		}
	}
	else
	{
		String old = "";
		if (file::is_file("notes.txt")) old = (String)file::load_temp("notes.txt")!!;
		DateTime dt = datetime::now();
		DString out;
		out.tinit();
		out.append(old);
		out.appendf("%04d-%02d-%02dT%02d:%02d:%02d\n\t", dt.year, (int)dt.month + 1, dt.day, dt.hour, dt.min, dt.sec);
		foreach (i, a : args[1..])
		{
			if (i > 0) out.append(" ");
			out.append(a);
		}
		out.append("\n");
		file::save("notes.txt", out.str_view())!!;
	}
}
