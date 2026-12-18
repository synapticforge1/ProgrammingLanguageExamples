// Rosetta Code: Read entire file - https://rosettacode.org/wiki/Read_entire_file
// Transliterated from main_c.c (Rosetta Code has no C3 solution). Task text: GFDL 1.3. See ATTRIBUTION.md.
import std::io;
import std::io::file;

fn void main()
{
	char[] data = file::load_temp("rsc/input.txt")!!;
	io::printn((String)data);
}
