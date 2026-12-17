// Rosetta Code: Menu - https://rosettacode.org/wiki/Menu
// Transliterated from main_py.py (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std::io;

String[5] items = { "fee fie", "huff and puff", "mirror mirror", "tick tock", "Exit" };

// Returns the chosen item, or "Exit" when stdin ends.
fn String menu()
{
	while (true)
	{
		io::printf("\n   M E N U\n\n");
		for (int i = 0; i < 5; i++)
		{
			io::printf("%d: %s\n", i + 1, items[i]);
		}
		io::printf("\nEnter your choice 1 - %d : ", 5);
		io::stdout().flush()!!;
		String? line = io::treadline();
		if (catch line)
		{
			return "Exit";
		}
		String? t = line.trim();
		int? index = t.to_int();
		if (try index)
		{
			if (index >= 1 && index <= 5) return items[index - 1];
		}
	}
}

fn void main()
{
	while (true)
	{
		String choice = menu();
		if (choice == "Exit")
		{
			io::printf("\nGoodbye!\n");
			break;
		}
		io::printf("\nYou chose : %s\n", choice);
	}
}
