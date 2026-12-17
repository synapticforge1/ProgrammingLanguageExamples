// Rosetta Code: Reflection/Get source - https://rosettacode.org/wiki/Reflection/Get_source
// Transliterated from main_go.go (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// C3 has no run-time reflection of source text (D73), so the program reads its own source file, main_c3.c3, finds the
// definition of some_func and prints its name, file, line and source text.
import std::io;
import std::io::file;

fn void some_func()
{
	io::printn("some_func called");
}

fn void main()
{
	String? text = (String)file::load_temp("main_c3.c3");
	if (catch text)
	{
		io::printn("cannot read the source file");
		return;
	}
	bool found = false;
	int n = 0;
	foreach (line : text.tsplit("\n"))
	{
		n++;
		if (!found && line.starts_with("fn void some_func("))
		{
			found = true;
			io::printfn("Name of function : some_func\nName of file     : main_c3.c3\nLine number      : %d\nSource           :", n);
		}
		if (found)
		{
			io::printn(line);
			if (line.starts_with("}")) break;
		}
	}
}
