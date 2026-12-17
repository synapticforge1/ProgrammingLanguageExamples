// Rosetta Code: User input/Text - https://rosettacode.org/wiki/User_input/Text
// Transliterated from main_py.py (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std::io;

fn void main()
{
	io::printf("Enter a Number: ");
	io::stdout().flush()!!;
	String? line = io::treadline();
	if (catch line)
	{
		io::printf("Error: Please enter a valid integer for the number.\n");
		return;
	}
	String? t = line.trim();
	int? number = t.to_int();
	if (catch number)
	{
		io::printf("Error: Please enter a valid integer for the number.\n");
		return;
	}
	io::printf("Enter a String: ");
	io::stdout().flush()!!;
	String str = "";
	String? sl = io::treadline();
	if (try sl)
	{
		str = sl;
	}
	io::printf("\n--- Results ---\nYour input:\n %d %s\n", number, str);
}
