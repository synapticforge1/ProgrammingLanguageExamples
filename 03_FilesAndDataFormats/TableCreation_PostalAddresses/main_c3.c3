// Rosetta Code: Table creation/Postal addresses - https://rosettacode.org/wiki/Table_creation/Postal_addresses
// Transliterated from main_py.py (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
// Works in work_c3/ (D82); removal retries (Windows can briefly hold a deleted file).
module postal;

import std::io, std::os, std::io::file, std::io::path, std::thread;

const int RECORD_LENGTH = 127; // 8 bytes id, 2 bytes text length, 117 bytes text
const String FILE_NAME = "work_c3/addresses.dat";

struct Address
{
	ulong id;
	String name;
	String street;
	String city;
	String state;
	String zip_code;
}

// Windows can briefly hold a deleted file, so removal retries.
fn void remove_work()
{
	for (int i = 0; i < 50; i++)
	{
		(void)file::delete(FILE_NAME);
		(void)path::rmdir("work_c3");
		if (!file::is_dir("work_c3")) return;
		thread::sleep_ms(20);
	}
	io::eprintn("cannot remove work_c3");
	os::exit(1);
}

// copy s into dst padded with spaces
fn void to_fixed_length(char[] dst, String s)
{
	foreach (i, &c : dst) *c = i < s.len ? s[i] : ' ';
}

fn void write_record(Address a)
{
	char[RECORD_LENGTH] rec;
	for (int i = 0; i < 8; i++) rec[i] = (char)(a.id >> (56 - 8 * i));
	rec[8] = 0;
	rec[9] = 117;
	to_fixed_length(rec[10..39], a.name);
	to_fixed_length(rec[40..89], a.street);
	to_fixed_length(rec[90..114], a.city);
	to_fixed_length(rec[115..116], a.state);
	to_fixed_length(rec[117..126], a.zip_code);
	File? f = file::open(FILE_NAME, "r+b");
	if (catch err = f)
	{
		io::eprintfn("%s", err);
		os::exit(1);
	}
	(void)f.seek((long)((a.id - 1) * RECORD_LENGTH));
	(void)f.write(&rec);
	(void)f.close();
}

// the text without its trailing spaces
fn String trim_end(char[] s)
{
	usz n = s.len;
	while (n > 0 && s[n - 1] == ' ') n--;
	return (String)s[:n];
}

fn void read_record(ulong id)
{
	char[RECORD_LENGTH] rec;
	File? f = file::open(FILE_NAME, "rb");
	if (catch err = f)
	{
		io::eprintfn("%s", err);
		os::exit(1);
	}
	(void)f.seek((long)((id - 1) * RECORD_LENGTH));
	(void)f.read(&rec);
	(void)f.close();
	ulong id2 = 0;
	for (int i = 0; i < 8; i++) id2 = (id2 << 8) | rec[i];
	if (id != id2)
	{
		io::printn("Database is corrupt");
		os::exit(1);
	}
	char[] text = rec[10..126];
	io::printfn("Id       : %d", id);
	io::printfn("Name     : %s", trim_end(text[0..29]));
	io::printfn("Street   : %s", trim_end(text[30..79]));
	io::printfn("City     : %s", trim_end(text[80..104]));
	io::printfn("State    : %s", (String)text[105..106]);
	io::printfn("Zip Code : %s", trim_end(text[107..116]));
	io::printn("");
}

fn int main(String[] args)
{
	remove_work();
	if (catch err = path::mkdir("work_c3", true))
	{
		io::eprintfn("%s", err);
		os::exit(1);
	}
	File? created = file::open(FILE_NAME, "wb");
	if (catch err = created)
	{
		io::eprintfn("%s", err);
		os::exit(1);
	}
	(void)created.close();
	Address[2] addresses = {
		{ 1, "FSF Inc.", "51 Franklin Street", "Boston", "MA", "02110-1301" },
		{ 2, "The White House", "The Oval Office, 1600 Pennsylvania Avenue NW", "Washington", "DC", "20500" },
	};
	// write the address records to the file
	foreach (a : addresses) write_record(a);

	// now read them back in reverse order and print them out
	for (ulong i = 2; i >= 1; i--) read_record(i);
	remove_work();
	return 0;
}
